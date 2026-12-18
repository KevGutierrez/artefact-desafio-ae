CREATE OR REPLACE TABLE pares_reverso AS
WITH compras AS (
    SELECT tx_id, card_id, mrch, ctry_mrch, mcg_id, amt,
           prch_date + prch_time AS ts,
           row_number() OVER (PARTITION BY card_id, mrch, ctry_mrch, mcg_id, amt
                              ORDER BY prch_date, prch_time, tx_id) AS n
    FROM vw_transacciones
    WHERE amt > 0
),
reversos AS (
    SELECT tx_id, card_id, mrch, ctry_mrch, mcg_id, -amt AS amt,
           prch_date + prch_time AS ts,
           row_number() OVER (PARTITION BY card_id, mrch, ctry_mrch, mcg_id, -amt
                              ORDER BY prch_date, prch_time, tx_id) AS n
    FROM vw_transacciones
    WHERE amt < 0
)
SELECT r.tx_id AS reverso_id,
       c.tx_id AS compra_id,
       c.ts <= r.ts AS compra_antes
FROM reversos r
JOIN compras c USING (card_id, mrch, ctry_mrch, mcg_id, amt, n);