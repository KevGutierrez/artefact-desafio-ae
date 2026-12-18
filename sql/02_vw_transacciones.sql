CREATE OR REPLACE VIEW vw_transacciones AS
SELECT
	t.rowid AS tx_id,
    CAST(t.card_id AS BIGINT)                                   AS card_id,
    t.product_name,
    CASE lower(strip_accents(trim(t.product_type)))
        WHEN 'credito' THEN 'Crédito' WHEN 'credit' THEN 'Crédito'
        WHEN 'debito'  THEN 'Débito'  WHEN 'debit'  THEN 'Débito'
    END                                                         AS product_type,
    CAST(t.amt AS DOUBLE)                                       AS amt,
    CAST(t.amt AS DOUBLE) <= 0                                  AS is_refund,   -- marca, no elimina
    CAST(t.is_xb AS INT)                                        AS is_xb,
    CAST(t.is_contactless AS INT)                               AS is_contactless,
    try_strptime(trim(t.prch_date), ['%d/%m/%Y','%d-%m-%Y'])::DATE AS prch_date,
    CAST(replace(trim(t.prch_time), '.', ':') AS TIME)          AS prch_time,
    pc.pais                                                     AS ctry_card,
    pm.pais                                                     AS ctry_mrch,
    pc.es_sudamerica                                            AS card_sudamerica,
    t.mrch,
    CAST(t.mcg_id AS INT)                                       AS mcg_id,
    COALESCE(m.mcg_name, 'Sin clasificar')                      AS mcg_name
FROM raw_transac t
LEFT JOIN dim_pais pc ON lower(strip_accents(trim(t.ctry_card))) = pc.clave
LEFT JOIN dim_pais pm ON lower(strip_accents(trim(t.ctry_mrch))) = pm.clave
LEFT JOIN mcg_list m  ON TRY_CAST(t.mcg_id AS INT) = TRY_CAST(m.mcg AS INT);

CREATE OR REPLACE VIEW vw_compras AS
SELECT * FROM vw_transacciones WHERE amt > 0;