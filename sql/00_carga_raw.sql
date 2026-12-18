CREATE OR REPLACE TABLE raw_transac AS
SELECT * FROM read_csv('C:/users/kevin/Documents/artefact-desafio-ae/db_transac.csv', header = true, all_varchar = true);

INSTALL excel;
LOAD excel;
CREATE OR REPLACE TABLE mcg_list AS
SELECT * FROM read_xlsx('C:/users/kevin/Documents/artefact-desafio-ae/mcg_list.xlsx');