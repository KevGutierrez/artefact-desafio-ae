-- Indicador 4: Top 10 de MCG por % de gasto
-- Denominador = gasto total de todas las categorías (incluye 'Sin clasificar')
CREATE OR REPLACE TABLE mart_top_comercios AS
WITH gasto AS (
    SELECT mcg_name, SUM(amt) AS gasto_usd
    FROM vw_compras
    GROUP BY mcg_name
)
SELECT rank() OVER (ORDER BY gasto_usd DESC)               AS ranking,
       mcg_name,
       round(gasto_usd, 2)                                 AS gasto_usd,
       round(100 * gasto_usd / SUM(gasto_usd) OVER (), 2)  AS pct_gasto
FROM gasto
QUALIFY ranking <= 10;

SELECT * FROM mart_top_comercios ORDER BY ranking;