CREATE OR REPLACE TABLE dim_pais AS
SELECT * FROM (VALUES
  -- (clave, nombre canónico, es_sudamerica)
  ('argentina',            'Argentina',            TRUE),
  ('bolivia',              'Bolivia',              TRUE),
  ('brasil',               'Brasil',               TRUE),
  ('brazil',               'Brasil',               TRUE),
  ('chile',                'Chile',                TRUE),
  ('colombia',             'Colombia',             TRUE),
  ('costa rica',           'Costa Rica',           FALSE),
  ('ecuador',              'Ecuador',              TRUE),
  ('el salvador',          'El Salvador',          FALSE),
  ('guatemala',            'Guatemala',            FALSE),
  ('honduras',             'Honduras',             FALSE),
  ('mexico',               'México',               FALSE),
  ('nicaragua',            'Nicaragua',            FALSE),
  ('panama',               'Panamá',               FALSE),
  ('paraguay',             'Paraguay',             TRUE),
  ('peru',                 'Perú',                 TRUE),
  ('republica dominicana', 'República Dominicana', FALSE),
  ('uruguay',              'Uruguay',              TRUE)
) AS t(clave, pais, es_sudamerica);