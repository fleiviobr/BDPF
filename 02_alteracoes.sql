-- 02_alteracoes.sql
-- Alterações estruturais. Executar uma única vez, logo após o 01.

-- A1: estoque mínimo por produto, para saber quando repor (pergunta P1).
ALTER TABLE produto
    ADD COLUMN estoque_minimo NUMERIC(10,3) NOT NULL DEFAULT 0
        CONSTRAINT ck_produto_estoque_minimo CHECK (estoque_minimo >= 0);

-- A2: produto vendido não pode ser excluído (RN09), então ele é desativado.
ALTER TABLE produto
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE;

-- A3: telefone com código do país, ex. "+55 (18) 99701-1001", tem 19 caracteres e não cabia em 15.
ALTER TABLE fornecedor
    ALTER COLUMN telefone TYPE VARCHAR(20);
