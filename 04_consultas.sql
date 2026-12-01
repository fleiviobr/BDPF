-- 04_consultas.sql
-- Estado de referência: banco recém-carregado (01, 02 e 03), ANTES do 05.
-- Total de uma venda = SUM(quantidade * preco_unitario) dos seus itens.

-- Q01 (P1) Quais produtos ativos estão abaixo do estoque mínimo e precisam ser repostos?
-- Recursos: comparação entre colunas da linha, AND.
SELECT nome, unidade_medida, qtd_estoque, estoque_minimo
FROM produto
WHERE qtd_estoque < estoque_minimo
  AND ativo = TRUE
ORDER BY nome;

-- Q02 Quais fornecedores são de Araçatuba ou têm "sítio" ou "chácara" no nome?
-- Recursos: OR, ILIKE.
SELECT nome, cidade, telefone
FROM fornecedor
WHERE cidade = 'Araçatuba'
   OR nome ILIKE 'sítio%'
   OR nome ILIKE 'chácara%'
ORDER BY nome;

-- Q03 Quais vendas foram pagas por PIX ou débito entre 17/11 e 19/11?
-- Recursos: IN, BETWEEN, AND.
SELECT id_venda, data_hora, forma_pagamento
FROM venda
WHERE forma_pagamento IN ('PIX', 'DEBITO')
  AND data_hora BETWEEN '2026-11-17 00:00' AND '2026-11-19 23:59:59'
ORDER BY data_hora;

-- Q04 Quais produtos não têm fornecedor cadastrado?
-- Recursos: IS NULL.
SELECT nome, unidade_medida, preco_venda
FROM produto
WHERE id_fornecedor IS NULL
ORDER BY nome;

-- Q05 Quais são os 5 produtos mais urgentes para repor (maior falta em relação ao mínimo)?
-- Recursos: ORDER BY com expressão, LIMIT.
SELECT nome, qtd_estoque, estoque_minimo,
       estoque_minimo - qtd_estoque AS falta
FROM produto
WHERE ativo = TRUE
ORDER BY falta DESC
LIMIT 5;

-- Q06 Qual a tabela de preços por categoria?
-- Recursos: INNER JOIN com 2 tabelas.
SELECT c.nome AS categoria, p.nome AS produto, p.unidade_medida, p.preco_venda
FROM produto p
INNER JOIN categoria c ON c.id_categoria = p.id_categoria
WHERE p.ativo = TRUE
ORDER BY c.nome, p.nome;

-- Q07 O que foi vendido no dia 20/11, com categoria e subtotal de cada item?
-- Recursos: INNER JOIN com 4 tabelas.
SELECT v.id_venda, v.data_hora, c.nome AS categoria, p.nome AS produto,
       iv.quantidade, p.unidade_medida, iv.preco_unitario,
       ROUND(iv.quantidade * iv.preco_unitario, 2) AS subtotal
FROM venda v
INNER JOIN item_venda iv ON iv.id_venda   = v.id_venda
INNER JOIN produto p     ON p.id_produto  = iv.id_produto
INNER JOIN categoria c   ON c.id_categoria = p.id_categoria
WHERE v.data_hora::date = '2026-11-20'
ORDER BY v.id_venda, p.nome;

-- Q08 (P4) Quais produtos nunca foram vendidos?
-- Recursos: LEFT JOIN mantendo produtos sem itens de venda.
SELECT p.nome, p.qtd_estoque, p.ativo
FROM produto p
LEFT JOIN item_venda iv ON iv.id_produto = p.id_produto
WHERE iv.id_produto IS NULL
ORDER BY p.nome;

-- Q09 (P2) Quantas vendas e quanto foi faturado em cada forma de pagamento?
-- Recursos: COUNT, SUM, GROUP BY.
SELECT v.forma_pagamento,
       COUNT(DISTINCT v.id_venda)                AS qtd_vendas,
       ROUND(SUM(iv.quantidade * iv.preco_unitario), 2) AS faturamento
FROM venda v
INNER JOIN item_venda iv ON iv.id_venda = v.id_venda
GROUP BY v.forma_pagamento
ORDER BY faturamento DESC;

-- Q10 (P3) Quais produtos mais venderam, em quantidade e valor, e qual a variação de preço?
-- Recursos: SUM, MIN, MAX, COUNT, GROUP BY.
SELECT p.nome, p.unidade_medida,
       COUNT(*)                                AS vezes_vendido,
       SUM(iv.quantidade)                      AS qtd_total,
       ROUND(SUM(iv.quantidade * iv.preco_unitario), 2) AS faturamento,
       MIN(iv.preco_unitario)                  AS menor_preco,
       MAX(iv.preco_unitario)                  AS maior_preco
FROM item_venda iv
INNER JOIN produto p ON p.id_produto = iv.id_produto
GROUP BY p.id_produto, p.nome, p.unidade_medida
ORDER BY faturamento DESC;

-- Q11 (P6) Quais categorias faturaram mais de R$ 40,00 no período?
-- Recursos: GROUP BY, HAVING.
SELECT c.nome AS categoria,
       ROUND(SUM(iv.quantidade * iv.preco_unitario), 2) AS faturamento
FROM categoria c
INNER JOIN produto p     ON p.id_categoria = c.id_categoria
INNER JOIN item_venda iv ON iv.id_produto  = p.id_produto
GROUP BY c.id_categoria, c.nome
HAVING SUM(iv.quantidade * iv.preco_unitario) > 40
ORDER BY faturamento DESC;

-- Q12 (P5) Qual o ticket médio e quais vendas ficaram acima dele?
-- Recursos: subconsulta no SELECT e no HAVING, subconsulta na cláusula FROM.
SELECT v.id_venda, v.data_hora, v.forma_pagamento,
       ROUND(SUM(iv.quantidade * iv.preco_unitario), 2) AS total_venda,
       (SELECT ROUND(AVG(t.total), 2)
          FROM (SELECT SUM(quantidade * preco_unitario) AS total
                  FROM item_venda GROUP BY id_venda) t) AS ticket_medio
FROM venda v
INNER JOIN item_venda iv ON iv.id_venda = v.id_venda
GROUP BY v.id_venda, v.data_hora, v.forma_pagamento
HAVING SUM(iv.quantidade * iv.preco_unitario) >
       (SELECT AVG(t.total)
          FROM (SELECT SUM(quantidade * preco_unitario) AS total
                  FROM item_venda GROUP BY id_venda) t)
ORDER BY total_venda DESC;
