-- Dimensión de países para Power BI (iso2 para mapas, grupo para el hallazgo de mercados)
CREATE OR REPLACE TABLE mart_dim_pais AS
SELECT * FROM (VALUES
  ('Argentina',            'AR', TRUE,  'Mercados principales'),
  ('Brasil',               'BR', TRUE,  'Mercados principales'),
  ('Chile',                'CL', TRUE,  'Mercados principales'),
  ('Colombia',             'CO', TRUE,  'Mercados principales'),
  ('México',               'MX', FALSE, 'Mercados principales'),
  ('Bolivia',              'BO', TRUE,  'Otros mercados'),
  ('Ecuador',              'EC', TRUE,  'Otros mercados'),
  ('Paraguay',             'PY', TRUE,  'Otros mercados'),
  ('Perú',                 'PE', TRUE,  'Otros mercados'),
  ('Uruguay',              'UY', TRUE,  'Otros mercados'),
  ('Costa Rica',           'CR', FALSE, 'Otros mercados'),
  ('El Salvador',          'SV', FALSE, 'Otros mercados'),
  ('Guatemala',            'GT', FALSE, 'Otros mercados'),
  ('Honduras',             'HN', FALSE, 'Otros mercados'),
  ('Nicaragua',            'NI', FALSE, 'Otros mercados'),
  ('Panamá',               'PA', FALSE, 'Otros mercados'),
  ('República Dominicana', 'DO', FALSE, 'Otros mercados')
) AS t(pais, iso2, es_sudamerica, grupo);

-- Indicador 3: Ticket regional = monto promedio por transacción, crédito, Sudamérica
-- País = país de emisión de la tarjeta (ctry_card)
CREATE OR REPLACE TABLE mart_ticket_regional_producto AS
SELECT product_name,
       COUNT(*)                AS transacciones,
       COUNT(DISTINCT card_id) AS tarjetas,
       round(AVG(amt), 2)      AS ticket_promedio
FROM vw_compras
WHERE product_type = 'Crédito' AND card_sudamerica
GROUP BY product_name;

CREATE OR REPLACE TABLE mart_ticket_regional_pais AS
SELECT ctry_card AS pais,
       product_name,
       COUNT(*)           AS transacciones,
       round(AVG(amt), 2) AS ticket_promedio
FROM vw_compras
WHERE product_type = 'Crédito' AND card_sudamerica
GROUP BY 1, 2;

SELECT * FROM mart_ticket_regional_producto ORDER BY 1;
SELECT * FROM mart_ticket_regional_pais ORDER BY 1, 2;

-- Control: no debe devolver filas (todo país de la vista está en la dimensión)
SELECT DISTINCT ctry_card FROM vw_transacciones
EXCEPT
SELECT pais FROM mart_dim_pais;