-- 05_manipulacao.sql
-- Atualizações e exclusões, cada uma com consulta de conferência antes e depois.
-- Executar após o 04. Altera o estado de referência das consultas.

-- U1 (individual): o preço do tomate subiu para R$ 9,50.
SELECT id_produto, nome, preco_venda FROM produto WHERE nome = 'Tomate italiano';
UPDATE produto SET preco_venda = 9.50 WHERE nome = 'Tomate italiano';
SELECT id_produto, nome, preco_venda FROM produto WHERE nome = 'Tomate italiano';
-- As vendas antigas mantêm 7,90 e 8,90 (RN07):
SELECT id_venda, quantidade, preco_unitario FROM item_venda WHERE id_produto = 4;

-- U2 (vários registros por condição): produtos com estoque zerado saem de linha.
SELECT id_produto, nome, qtd_estoque, ativo FROM produto WHERE qtd_estoque = 0;
UPDATE produto SET ativo = FALSE WHERE qtd_estoque = 0;
SELECT id_produto, nome, qtd_estoque, ativo FROM produto WHERE qtd_estoque = 0;

-- U3 (cálculo): baixa no estoque dos produtos da venda 12.
SELECT p.id_produto, p.nome, p.qtd_estoque, iv.quantidade AS vendido
FROM produto p JOIN item_venda iv ON iv.id_produto = p.id_produto
WHERE iv.id_venda = 12;
UPDATE produto p
SET qtd_estoque = p.qtd_estoque - iv.quantidade
FROM item_venda iv
WHERE iv.id_produto = p.id_produto
  AND iv.id_venda = 12;
SELECT p.id_produto, p.nome, p.qtd_estoque
FROM produto p JOIN item_venda iv ON iv.id_produto = p.id_produto
WHERE iv.id_venda = 12;

-- D1 (dependência com CASCADE): a venda 10 foi lançada por engano. Os itens saem junto (RN09).
SELECT * FROM venda      WHERE id_venda = 10;
SELECT * FROM item_venda WHERE id_venda = 10;
DELETE FROM venda WHERE id_venda = 10;
SELECT * FROM venda      WHERE id_venda = 10;
SELECT * FROM item_venda WHERE id_venda = 10;

-- D2 (dependência com SET NULL): a Chácara Santa Luzia deixou de fornecer (RN03).
SELECT id_produto, nome, id_fornecedor FROM produto WHERE id_fornecedor = 4;
DELETE FROM fornecedor WHERE nome = 'Chácara Santa Luzia';
SELECT id_produto, nome, id_fornecedor FROM produto WHERE nome IN ('Abobrinha', 'Mamão formosa', 'Cenoura');

-- D3 (categoria sem produtos): a banca não vai mais vender cogumelos.
SELECT c.id_categoria, c.nome, COUNT(p.id_produto) AS produtos
FROM categoria c LEFT JOIN produto p ON p.id_categoria = c.id_categoria
WHERE c.nome = 'Cogumelos' GROUP BY c.id_categoria, c.nome;
DELETE FROM categoria
WHERE nome = 'Cogumelos'
  AND NOT EXISTS (SELECT 1 FROM produto p WHERE p.id_categoria = categoria.id_categoria);
SELECT * FROM categoria WHERE nome = 'Cogumelos';
