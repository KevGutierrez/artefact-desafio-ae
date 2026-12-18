-- Indicador 1: Volumen = tarjetas únicas con compras, por tipo y trimestre
CREATE OR REPLACE TABLE mart_volumen AS
SELECT year(prch_date)       AS anio,
       quarter(prch_date)    AS trimestre,
       product_type,
       COUNT(DISTINCT card_id) AS tarjetas
FROM vw_compras
GROUP BY 1, 2, 3;

-- KPIs generales para la página de resumen del dashboard
CREATE OR REPLACE TABLE mart_kpis AS
SELECT COUNT(DISTINCT card_id)                                 AS tarjetas_totales,
       COUNT(*)                                                AS compras,
       round(SUM(amt))                                         AS gasto_total_usd,
       round(SUM(amt) FILTER (WHERE product_type = 'Crédito')) AS gasto_credito_usd
FROM vw_compras;

SELECT * FROM mart_volumen ORDER BY 1, 2, 3;
SELECT * FROM mart_kpis;