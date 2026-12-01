-- 06_testes_integridade.sql
-- Testes INTENCIONALMENTE INVÁLIDOS. Executar um de cada vez, sobre a carga inicial (01, 02, 03).
-- Todos são rejeitados, então nenhum altera os dados. Os erros abaixo foram
-- observados no PostgreSQL 18 (mensagens em português da instalação).
-- Obs.: inserts rejeitados consomem valores do IDENTITY, então os próximos ids pulam números.

-- T1, duplicidade de valor único (RN01)
-- Esperado: rejeitar categoria com nome repetido.
INSERT INTO categoria (nome) VALUES ('Folhas');
-- Observado: ERRO: duplicar valor da chave viola a restrição de unicidade "categoria_nome_key"
--            DETALHE: Chave (nome)=(Folhas) já existe.

-- T2, referência a registro inexistente (RN02)
-- Esperado: rejeitar produto com categoria 999, que não existe.
INSERT INTO produto (nome, unidade_medida, preco_venda, id_categoria)
VALUES ('Repolho roxo', 'UN', 6.00, 999);
-- Observado: ERRO: inserção ou atualização em tabela "produto" viola restrição de chave
--            estrangeira "produto_id_categoria_fkey"
--            DETALHE: Chave (id_categoria)=(999) não está presente na tabela "categoria".

-- T3, ausência de valor obrigatório (RN08)
-- Esperado: rejeitar venda sem forma de pagamento.
INSERT INTO venda (data_hora) VALUES ('2026-11-22 08:00');
-- Observado: ERRO: o valor nulo na coluna "forma_pagamento" da relação "venda" viola a
--            restrição de não-nulo

-- T4, violação de CHECK (RN04)
-- Esperado: rejeitar unidade de medida fora de KG, UN, MACO.
INSERT INTO produto (nome, unidade_medida, preco_venda, id_categoria)
VALUES ('Água de coco', 'LT', 5.00, 3);
-- Observado: ERRO: a nova linha da relação "produto" viola a restrição de verificação
--            "ck_produto_unidade"

-- T5, violação de CHECK (RN05)
-- Esperado: rejeitar estoque negativo (vender mais do que há).
UPDATE produto SET qtd_estoque = qtd_estoque - 10 WHERE nome = 'Mandioca';
-- Observado: ERRO: a nova linha da relação "produto" viola a restrição de verificação
--            "ck_produto_estoque"
--            DETALHE: Registro que falhou contém (13, Mandioca, KG, 6.00, -7.000, 5, null, 8.000, t).

-- T6, duplicidade de chave primária (RN06)
-- Esperado: rejeitar o mesmo produto duas vezes na mesma venda.
INSERT INTO item_venda (id_venda, id_produto, quantidade, preco_unitario)
VALUES (1, 1, 1, 3.00);
-- Observado: ERRO: duplicar valor da chave viola a restrição de unicidade "item_venda_pkey"
--            DETALHE: Chave (id_venda, id_produto)=(1, 1) já existe.

-- T7, exclusão bloqueada por dependência (RN09)
-- Esperado: rejeitar exclusão de produto que já foi vendido.
DELETE FROM produto WHERE nome = 'Alface crespa';
-- Observado: ERROR: update or delete on table "produto" violates RESTRICT setting of foreign key
--            constraint "item_venda_id_produto_fkey" on table "item_venda"
--            DETAIL: Key (id_produto)=(1) is referenced from table "item_venda".
