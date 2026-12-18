# Masterplop: Desafío Analytics Engineer

Análisis de 2,4 M de transacciones con tarjeta (ene-jun 2024, 59.997 tarjetas, 17 países) con DuckDB y Power BI.

## 1. Resultados clave

**Campaña de cashback (mayo 2024):** costo total **178.608,19 USD**, con **4.029 tarjetas** impactadas.

| Indicador | Resultado |
|---|---|
| Volumen (tarjetas con compras) | Crédito: 46.747 (Q1) → 51.037 (Q2). Débito: 8.224 → 8.960 |
| Ticket trimestral (crédito) | 3.232 → 5.025 USD por tarjeta (+55%) |
| Ticket regional | Dos grupos de mercados: Argentina, Brasil, Chile y Colombia tienen un ticket ≈ 2,5 veces mayor que Bolivia, Ecuador, Paraguay, Perú y Uruguay |
| Top comercios | Supermercados (22,2%) y restaurantes (17,1%) lideran; el top 10 concentra 91,5% del gasto |
| Adopción contactless | ≈ 70% del gasto en 5 países (México, Colombia, Brasil, Argentina, Chile), ≈ 20% en los otros 12 |

## 2. Arquitectura

Tres capas, cada una con una responsabilidad:

- **Raw:** `raw_transac` y `mcg_list`, cargados como texto para no perder filas por tipos mal inferidos.
- **Limpia:** `vw_transacciones` aplica todas las reglas de calidad una sola vez; `vw_compras` deja solo compras (`amt > 0`). Todos los indicadores leen de ahí.
- **Marts:** cada script `03`-`08` crea sus tablas `mart_*`, que son las únicas que lee Power BI (vía ODBC). Así el dashboard no recalcula lógica de negocio.

Reproducir: cargar los archivos en `data/` y ejecutar `sql/` en orden numérico.

## 3. Decisiones sobre los datos y su impacto

| Hallazgo | Decisión | Impacto |
|---|---|---|
| 480.896 fechas (20,0%) en formato `dd-mm-yyyy` en vez de `dd/mm/yyyy` | Parseo con lista de formatos; se verificó que no hay mezcla día/mes | Se recuperó el 100% de las filas |
| 480.350 horas (20,0%) como `HH.MM.SS` | Se reemplaza `.` por `:` | 0 filas descartadas. Fecha y hora fallan de forma independiente (96.424 filas con ambas vs ~96.254 esperadas por azar): ruido aleatorio, no dos fuentes distintas |
| `product_type` con 6 variantes (Credit/Credito/Crédito, Debit/Debito/Débito) | Normalizado a Crédito y Débito. No existe Prepago | Sin normalizar, los filtros de crédito habrían subestimado la base |
| Países con variantes de idioma y tilde | Tabla de mapeo `dim_pais` (17 países) | Base para identificar tarjetas chilenas y compras fuera de Chile |
| 12.000 filas (0,5%) con `mcg_id = 35`, fuera del maestro (1-25) | Se conservan como "Sin clasificar" | 4 de los 5 indicadores y el cashback no dependen del MCG; eliminarlas habría sesgado el costo de la campaña. No entra al top 10 |
| 2.400 montos negativos (0,1%; -427.447 USD) | Se excluyen de los indicadores y se prueba su efecto en el cashback | Ver sección 5 |
| `is_xb` | No se usa. Coincide con `ctry_card <> ctry_mrch` solo en 40% de las filas | El cashback usa `ctry_mrch`, como pide el enunciado |
| `amt` | Ya está en USD (diccionario) | No requiere conversión; el tope de 50 USD se aplica directo |

**Montos negativos.** Se intentó emparejar cada uno con una compra (misma tarjeta, comercio, MCG y monto opuesto): 0 pares, y las coincidencias parciales (36 y 74) son iguales a las que ocurren por azar entre compras normales (30 y 76). Su distribución de magnitudes es casi idéntica a la de las compras y se reparten igual en crédito y débito (0,100% y 0,099%), lo que apunta a error de signo, aunque los datos no permiten confirmarlo. Por eso se excluyen y se mide la sensibilidad.

## 4. Definición de los indicadores

| Indicador | Definición |
|---|---|
| Volumen | Tarjetas únicas con al menos una compra, por tipo y trimestre |
| Ticket trimestral | Gasto total de crédito ÷ tarjetas de crédito con compras en el trimestre |
| Ticket regional | Monto promedio **por transacción**, crédito, países sudamericanos, por producto. País = emisión de la tarjeta |
| Top comercios | % del gasto total (todos los productos, incluida "Sin clasificar" en el denominador) por categoría de comercio, top 10 |
| Adopción contactless | % del **gasto** (no de transacciones) con contactless, por país de la tarjeta |

## 5. Cashback de mayo 2024

**Lógica:** tarjetas de crédito con `ctry_card = 'Chile'`, compras con `ctry_mrch <> 'Chile'` en mayo 2024 (`>= 05-01` y `< 06-01`). Se suma el gasto **por tarjeta**, se multiplica por 7% y se aplica el tope: `LEAST(gasto × 0.07, 50)`. El tope va después de agregar, no por transacción, porque el límite es por tarjeta. `COALESCE` evita que una tarjeta sin gasto elegible reciba el tope por un `NULL`.

| Escenario | Costo USD | Tarjetas | En el tope | Ahorro por tope |
|---|---|---|---|---|
| **Principal** (solo compras) | **178.608,19** | **4.029** | 2.681 (66,5%) | 334.298,04 |
| Sensibilidad (negativos como compras) | 178.662,01 | 4.029 | 2.685 | 334.793,88 |

- La decisión sobre los negativos cambia el costo en **53,82 USD (0,03%)**: el tope absorbe casi todo el efecto.
- Sin tope, la campaña costaría ≈ 512.906 USD; el tope reduce el costo en 65%.
- El tope se alcanza con 714,29 USD de gasto elegible; el 75% del costo está en las tarjetas topadas.
- Universo: 4.156 tarjetas de crédito chilenas, 97% con compras fuera de Chile en mayo.

## 6. Hallazgos y recomendaciones al cliente

1. **Revisar el código `mcg_id = 35`**, que no existe en el maestro (12.000 transacciones).
2. **Revisar los 2.400 montos negativos sin compra asociada**: antes de cualquier pago de cashback, confirmar si son devoluciones sin enlace o errores de captura.
3. **Estandarizar formatos de ingesta** (fechas, horas, tipo de producto, nombres de país): ≈ 20% de las filas llegaban con formato alterno.
4. **Corregir o retirar `is_xb`**, porque no refleja el hecho que dice medir.
5. **Valorar el diseño del tope:** dos de cada tres tarjetas lo alcanzan, así que el costo se mueve casi proporcionalmente con él.
6. El gasto por tarjeta de crédito creció 55% de Q1 a Q2: +9% tarjetas activas, +18% compras por tarjeta y +32% monto por compra. Es un patrón observado; los datos no permiten atribuirle una causa.

## 7. Dashboard

 [PDF](dashboard/masterplop_dashboard.pdf) · archivo `.pbix` en `dashboard/`


## 8. Uso de IA

Detalle en [docs/ai_log.md](docs/ai_log.md).