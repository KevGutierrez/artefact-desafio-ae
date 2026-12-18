CREATE OR REPLACE VIEW vw_compras AS
SELECT * FROM vw_transacciones WHERE NOT is_refund;