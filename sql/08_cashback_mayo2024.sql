-- Reto: cashback de mayo 2024
-- Universo: tarjetas de crédito chilenas, compras en comercios fuera de Chile, mayo 2024
-- Tope de 50 USD por tarjeta, aplicado DESPUÉS de sumar el gasto de cada tarjeta
CREATE OR REPLACE TABLE mart_cashback_tarjeta AS
SELECT card_id,
       COALESCE(SUM(amt) FILTER (WHERE amt > 0), 0) AS gasto_principal,  -- solo compras
       SUM(abs(amt))                                AS gasto_abs         -- sensibilidad
FROM vw_transacciones
WHERE product_type = 'Crédito'
  AND ctry_card = 'Chile'
  AND ctry_mrch <> 'Chile'
  AND prch_date >= DATE '2024-05-01' AND prch_date < DATE '2024-06-01'
GROUP BY card_id;

CREATE OR REPLACE TABLE mart_cashback_resumen AS
SELECT escenario,
       round(SUM(LEAST(gasto * 0.07, 50)), 2)                     AS costo_usd,
       COUNT(*) FILTER (WHERE gasto > 0)                          AS tarjetas_impactadas,
       COUNT(*) FILTER (WHERE gasto * 0.07 > 50)                  AS tarjetas_en_tope,
       round(SUM(gasto * 0.07) - SUM(LEAST(gasto * 0.07, 50)), 2) AS ahorro_por_tope,
       round(SUM(gasto * 0.07), 2)                                AS costo_sin_tope_usd
FROM (
    SELECT '1. Principal: solo compras (amt > 0)' AS escenario, gasto_principal AS gasto
    FROM mart_cashback_tarjeta
    UNION ALL
    SELECT '2. Sensibilidad: negativos como compras (abs)', gasto_abs
    FROM mart_cashback_tarjeta
)
GROUP BY escenario;

CREATE OR REPLACE TABLE mart_cashback_tramos AS
WITH t AS (
    SELECT gasto_principal * 0.07 AS bruto
    FROM mart_cashback_tarjeta
    WHERE gasto_principal > 0
)
SELECT CASE WHEN bruto < 10 THEN '1. < 10'
            WHEN bruto < 25 THEN '2. 10 - 25'
            WHEN bruto < 50 THEN '3. 25 - 50'
            ELSE '4. Tope (>= 50)' END AS tramo,
       COUNT(*)                        AS tarjetas,
       round(SUM(LEAST(bruto, 50)), 2) AS costo_usd
FROM t
GROUP BY 1;

SELECT * FROM mart_cashback_resumen ORDER BY escenario;
SELECT * FROM mart_cashback_tramos ORDER BY tramo;