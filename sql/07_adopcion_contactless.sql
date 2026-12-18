-- Indicador 5: % de gasto contactless por país de la tarjeta, ordenado de mayor a menor
CREATE OR REPLACE TABLE mart_contactless_pais AS
SELECT ctry_card AS pais,
       round(SUM(amt), 2)                                   AS gasto_total,
       round(SUM(amt) FILTER (WHERE is_contactless = 1), 2) AS gasto_contactless,
       round(100 * SUM(amt) FILTER (WHERE is_contactless = 1) / SUM(amt), 2) AS pct_contactless
FROM vw_compras
GROUP BY ctry_card;

SELECT * FROM mart_contactless_pais ORDER BY pct_contactless DESC;