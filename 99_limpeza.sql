-- 99_limpeza.sql
-- ATENÇÃO: SCRIPT DESTRUTIVO. Apaga todas as tabelas e dados do projeto.
-- Uso opcional, somente no ambiente de testes, para recomeçar do zero.
-- Não faz parte da execução normal.

DROP TABLE IF EXISTS item_venda;
DROP TABLE IF EXISTS venda;
DROP TABLE IF EXISTS produto;
DROP TABLE IF EXISTS fornecedor;
DROP TABLE IF EXISTS categoria;
