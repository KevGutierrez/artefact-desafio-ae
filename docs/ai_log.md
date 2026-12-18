# AI Log

Usé Claude como apoyo durante todo el desafío. Ejecuté cada consulta en DuckDB, comprobé los resultados y rechacé o corregí lo que no cuadraba.

## Prompts que más me ayudaron

| Prompt (resumido) | Qué aportó la IA | Resultado |
|---|---|---|
| "Me han compartido este desafío, ayúdame con una ruta de trabajo organizada" | Plan por fases, estructura del repo y capas (raw, limpia, marts) | Orden de trabajo que seguí hasta el final |
| "480.896 fechas no parsean con `try_strptime`" | Sugirió no descartarlas y ver su "forma" con `regexp_replace`; propuso parsear con lista de formatos | Era `dd-mm-yyyy`: recuperé el 100% de las filas |
| "Hay 12.000 filas con `mcg_id` fuera del maestro, ¿qué hago?" | Tabla de impacto por indicador: solo el Top 10 depende del MCG | Las conservé como "Sin clasificar" |
| "¿No vale verificar que las devoluciones vengan en pares con una compra?" (idea mía) | Diseñó el emparejamiento 1 a 1 con `row_number()` y un diagnóstico por criterios | 0 pares; las coincidencias parciales eran azar. Decisión basada en datos |
| "¿Por qué dos escenarios para el cashback?" | Explicó la sensibilidad como prueba de robustez | Diferencia de 53,82 USD (0,03%): el tope absorbe el efecto |


## Dónde la IA se equivocó y cómo lo corregí

- **Afirmó que `ctry_mrch` tenía un valor vacío** a partir de una frase ambigua mía. Pregunté en qué lo veía, no había evidencia y lo verifiqué con una consulta: 0 nulos y 0 vacíos. Descarté ese tratamiento.
- **Atribuyó la falta de pares a los decimales de los montos.** Las cifras mostraron que ambos lados tenían decimales; la hipótesis era incorrecta y la sustituí por un diagnóstico por criterios.
- **Leyó mal el rango de fechas** (usó mínimo y máximo de texto). Lo corregí calculando el rango tras parsear.
- **Su primera propuesta para los reversos** (excluir solo el negativo) no consideraba la compra original; mi pregunta mejoró el enfoque.

## Cómo lo usé

Pedí explicaciones de cada instrucción, sobre todo del cashback: tope después de agregar por tarjeta, `LEAST` con `COALESCE` para evitar que un `NULL` reciba el tope, y filtro de fechas con `>=` y `<`. Validé las cifras con controles cruzados: las tarjetas sumaron 59.997, el gasto por país coincidió con el denominador del Top 10, y los tramos del cashback sumaron 4.029 tarjetas y 178.608,19 USD.