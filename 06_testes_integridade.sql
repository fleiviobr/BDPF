-- 06_testes_integridade.sql
-- Testes INTENCIONALMENTE INVÁLIDOS. Executar um de cada vez, sobre a carga inicial (01, 02, 03).
-- Todos devem ser rejeitados, então nenhum altera o banco.

-- T1, duplicidade de valor único (RN01)
-- Esperado: rejeitar categoria com nome repetido.
INSERT INTO categoria (nome) VALUES ('Folhas');

-- T2, referência a registro inexistente (RN02)
-- Esperado: rejeitar produto com categoria 999, que não existe.
INSERT INTO produto (nome, unidade_medida, preco_venda, id_categoria)
VALUES ('Repolho roxo', 'UN', 6.00, 999);

-- T3, ausência de valor obrigatório (RN08)
-- Esperado: rejeitar venda sem forma de pagamento.
INSERT INTO venda (data_hora) VALUES ('2026-11-22 08:00');

-- T4, violação de CHECK (RN04)
-- Esperado: rejeitar unidade de medida fora de KG, UN, MACO.
INSERT INTO produto (nome, unidade_medida, preco_venda, id_categoria)
VALUES ('Água de coco', 'LT', 5.00, 3);

-- T5, violação de CHECK (RN05)
-- Esperado: rejeitar estoque negativo (vender mais do que há).
UPDATE produto SET qtd_estoque = qtd_estoque - 10 WHERE nome = 'Mandioca';

-- T6, duplicidade de chave primária (RN06)
-- Esperado: rejeitar o mesmo produto duas vezes na mesma venda.
INSERT INTO item_venda (id_venda, id_produto, quantidade, preco_unitario)
VALUES (1, 1, 1, 3.00);

-- T7, exclusão bloqueada por dependência (RN09)
-- Esperado: rejeitar exclusão de produto que já foi vendido.
DELETE FROM produto WHERE nome = 'Alface crespa';
