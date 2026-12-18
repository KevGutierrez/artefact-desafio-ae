-- Volumen y rango de fechas
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT card_id) AS tarjetas,
       MIN(try_strptime(prch_date, '%d/%m/%Y')) AS fecha_min,
       MAX(try_strptime(prch_date, '%d/%m/%Y')) AS fecha_max
FROM raw_transac;

-- Valores distintos de las categóricas
SELECT product_type, COUNT(*) FROM raw_transac GROUP BY 1 ORDER BY 2 DESC;
SELECT DISTINCT ctry_card FROM raw_transac ORDER BY 1;
SELECT DISTINCT ctry_mrch FROM raw_transac ORDER BY 1;

-- Fechas que no parsean
SELECT COUNT(*) FROM raw_transac
WHERE try_strptime(prch_date, '%d/%m/%Y') IS NULL;

-- Formatos de fechas nulas
SELECT regexp_replace(prch_date, '[0-9]', 'N', 'g') AS patron,
       COUNT(*)        AS filas,
       MIN(prch_date)  AS ejemplo_min,
       MAX(prch_date)  AS ejemplo_max
FROM raw_transac
WHERE try_strptime(prch_date, '%d/%m/%Y') IS NULL
GROUP BY 1
ORDER BY 2 DESC;

-- Fechas dd/mm y mm/dd
SELECT
  COUNT(*) FILTER (WHERE TRY_CAST(split_part(prch_date,'/',1) AS INT) > 12) AS primer_valor_mayor_12,
  COUNT(*) FILTER (WHERE TRY_CAST(split_part(prch_date,'/',2) AS INT) > 12) AS segundo_valor_mayor_12
FROM raw_transac
WHERE prch_date LIKE '%/%/%';

SELECT
  COUNT(*) FILTER (WHERE TRY_CAST(split_part(prch_date,'-',1) AS INT) > 12) AS primer_valor_mayor_12,
  COUNT(*) FILTER (WHERE TRY_CAST(split_part(prch_date,'-',2) AS INT) > 12) AS segundo_valor_mayor_12
FROM raw_transac
WHERE prch_date LIKE '%-%-%';

-- Nulos, montos <= 0, duplicados exactos
SELECT COUNT(*) FILTER (WHERE TRY_CAST(amt AS DOUBLE) IS NULL) AS amt_nulo,
       COUNT(*) FILTER (WHERE TRY_CAST(amt AS DOUBLE) <= 0)     AS amt_no_positivo
FROM raw_transac;

SELECT COUNT(*) - COUNT(DISTINCT (card_id, prch_date, prch_time, amt, mrch)) AS duplicados
FROM raw_transac;

-- Un card_id con más de un tipo o producto
SELECT card_id, COUNT(DISTINCT product_type), COUNT(DISTINCT product_name)
FROM raw_transac GROUP BY 1 HAVING COUNT(DISTINCT product_name) > 1 LIMIT 20;

-- mcg_id sin match en el maestro
SELECT COUNT(*) FROM raw_transac t
LEFT JOIN mcg_list m ON TRY_CAST(t.mcg_id AS INT) = TRY_CAST(m.mcg AS INT)
WHERE m.mcg IS NULL;

-- Verificar qué valor tienen los mcg_id sin match en el maestro
SELECT t.mcg_id, COUNT(*) AS filas
FROM raw_transac t
LEFT JOIN mcg_list m ON TRY_CAST(t.mcg_id AS INT) = TRY_CAST(m.mcg AS INT)
WHERE m.mcg IS NULL
GROUP BY 1;

-- Fechas sin parsear tras el parseo final (esperado 0)
SELECT COUNT(*) FROM raw_transac
WHERE try_strptime(trim(prch_date), ['%d/%m/%Y','%d-%m-%Y']) IS NULL;

-- Montos <= 0: negativos vs cero, por tipo, y gasto afectado
SELECT CASE WHEN TRY_CAST(amt AS DOUBLE) < 0 THEN 'negativo' ELSE 'cero' END AS tipo,
       product_type, COUNT(*) AS filas, SUM(TRY_CAST(amt AS DOUBLE)) AS suma
FROM raw_transac
WHERE TRY_CAST(amt AS DOUBLE) <= 0
GROUP BY 1, 2 ORDER BY 1, 2;

-- Rango real de montos (outliers)
SELECT MIN(TRY_CAST(amt AS DOUBLE)), MAX(TRY_CAST(amt AS DOUBLE)),
       quantile_cont(TRY_CAST(amt AS DOUBLE), [0.5, 0.99]) FROM raw_transac;

--  Flags solo 0/1
SELECT is_xb, is_contactless, COUNT(*) FROM raw_transac GROUP BY 1, 2 ORDER BY 1, 2;

-- Nulos o vacíos en columnas clave
SELECT COUNT(*) FILTER (WHERE card_id IS NULL OR trim(card_id) = '')     AS card_nulo,
       COUNT(*) FILTER (WHERE ctry_card IS NULL OR trim(ctry_card) = '') AS ctry_card_nulo,
       COUNT(*) FILTER (WHERE ctry_mrch IS NULL OR trim(ctry_mrch) = '') AS ctry_mrch_nulo,
       COUNT(*) FILTER (WHERE mcg_id IS NULL OR trim(mcg_id) = '')       AS mcg_nulo
FROM raw_transac;