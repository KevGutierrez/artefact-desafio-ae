-- Indicador 2: Ticket trimestral = gasto total / tarjetas con compras (solo crédito)
CREATE OR REPLACE TABLE mart_ticket_trimestral AS
SELECT year(prch_date)    AS anio,
       quarter(prch_date) AS trimestre,
       COUNT(DISTINCT card_id)                         AS tarjetas_activas,
       round(SUM(amt), 2)                              AS gasto_total,
       round(SUM(amt) / COUNT(DISTINCT card_id), 2)    AS ticket_por_tarjeta
FROM vw_compras
WHERE product_type = 'Crédito'
GROUP BY 1, 2;

-- Apoyo: evolución mensual (explica el salto Q1 -> Q2)
CREATE OR REPLACE TABLE mart_ticket_mensual AS
SELECT CAST(date_trunc('month', prch_date) AS DATE) AS mes,
       COUNT(*)                AS transacciones,
       COUNT(DISTINCT card_id) AS tarjetas,
       round(SUM(amt))         AS gasto_usd,
       round(AVG(amt), 1)      AS ticket_por_transaccion
FROM vw_compras
WHERE product_type = 'Crédito'
GROUP BY 1;

SELECT * FROM mart_ticket_trimestral ORDER BY 1, 2;
SELECT * FROM mart_ticket_mensual ORDER BY 1;