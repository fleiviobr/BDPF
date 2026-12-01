-- 03_dados.sql
-- Carga inicial com dados fictícios. Executar em banco recém-criado (01 e 02),
-- pois as chaves estrangeiras abaixo contam com os ids gerados em ordem (1, 2, 3...).

-- Categoria 6 (Cogumelos) fica sem produtos, para o LEFT JOIN e o DELETE.
INSERT INTO categoria (nome) VALUES
    ('Folhas'),      -- 1
    ('Legumes'),     -- 2
    ('Frutas'),      -- 3
    ('Temperos'),    -- 4
    ('Raízes'),      -- 5
    ('Cogumelos');   -- 6

-- Fornecedor 5 (Frutas do Vale) fica sem produtos.
INSERT INTO fornecedor (nome, telefone, cidade) VALUES
    ('Sítio Boa Vista',               '+55 (18) 99701-1001', 'Birigui'),      -- 1
    ('Horta Irmãos Tanaka',           '+55 (18) 99702-2002', 'Araçatuba'),    -- 2
    ('Ceasa Distribuidora Noroeste',  '+55 (18) 3641-3003',  'Araçatuba'),    -- 3
    ('Chácara Santa Luzia',           '+55 (18) 99704-4004', 'Coroados'),     -- 4
    ('Frutas do Vale',                '+55 (18) 99705-5005', 'Penápolis');    -- 5

-- Produtos 8, 11 e 13 sem fornecedor (compra na feira / horta própria).
-- Produtos 5, 11 e 14 nunca vendidos. 5 e 11 com estoque zerado.
INSERT INTO produto (nome, unidade_medida, preco_venda, qtd_estoque, estoque_minimo, id_categoria, id_fornecedor) VALUES
    ('Alface crespa',   'UN',    3.00, 25,     10, 1, 2),     -- 1
    ('Rúcula',          'MACO',  3.50, 12,      8, 1, 2),     -- 2
    ('Couve manteiga',  'MACO',  3.00,  4,      6, 1, 1),     -- 3
    ('Tomate italiano', 'KG',    8.90, 30.000, 10, 2, 3),     -- 4
    ('Abobrinha',       'KG',    6.50,  0,      5, 2, 4),     -- 5
    ('Pimentão verde',  'KG',    9.80,  8.500,  5, 2, 3),     -- 6
    ('Banana prata',    'KG',    6.90, 40.000, 15, 3, 3),     -- 7
    ('Laranja pera',    'KG',    4.50, 50.000, 20, 3, NULL),  -- 8
    ('Mamão formosa',   'KG',    7.20, 18.000,  8, 3, 4),     -- 9
    ('Cheiro-verde',    'MACO',  2.50, 20,     10, 4, 1),     -- 10
    ('Hortelã',         'MACO',  3.00,  0,      5, 4, NULL),  -- 11
    ('Cenoura',         'KG',    5.40, 22.000, 10, 5, 4),     -- 12
    ('Mandioca',        'KG',    6.00,  3.000,  8, 5, NULL),  -- 13
    ('Batata-doce',     'KG',    5.90, 15.000,  6, 5, 1);     -- 14

INSERT INTO venda (data_hora, forma_pagamento) VALUES
    ('2026-11-16 07:42', 'PIX'),        -- 1
    ('2026-11-16 08:15', 'DINHEIRO'),   -- 2
    ('2026-11-16 10:30', 'DEBITO'),     -- 3
    ('2026-11-17 07:55', 'PIX'),        -- 4
    ('2026-11-17 09:20', 'CREDITO'),    -- 5
    ('2026-11-18 08:05', 'DINHEIRO'),   -- 6
    ('2026-11-18 11:10', 'PIX'),        -- 7
    ('2026-11-19 07:30', 'DEBITO'),     -- 8
    ('2026-11-20 08:45', 'PIX'),        -- 9
    ('2026-11-20 10:05', 'DINHEIRO'),   -- 10
    ('2026-11-21 07:50', 'CREDITO'),    -- 11
    ('2026-11-21 09:35', 'PIX');        -- 12

-- Tabela de movimentação (30 itens). O tomate custava 7,90 até 17/11 (RN07).
INSERT INTO item_venda (id_venda, id_produto, quantidade, preco_unitario) VALUES
    (1,  1, 2,     3.00), (1,  4, 1.250, 7.90), (1, 10, 1,     2.50),
    (2,  7, 2.000, 6.90), (2,  8, 3.000, 4.50),
    (3,  2, 1,     3.50), (3,  1, 1,     3.00), (3, 12, 0.800, 5.40),
    (4,  4, 2.000, 7.90), (4,  6, 0.500, 9.80),
    (5,  9, 1.600, 7.20), (5,  7, 1.200, 6.90), (5,  3, 2,     3.00),
    (6, 13, 1.500, 6.00), (6, 10, 2,     2.50),
    (7,  4, 1.500, 8.90), (7,  1, 3,     3.00), (7,  2, 2,     3.50),
    (8,  8, 5.000, 4.50),
    (9, 12, 1.000, 5.40), (9,  4, 0.750, 8.90), (9, 10, 1,     2.50),
    (10, 7, 1.500, 6.90), (10, 9, 2.100, 7.20),
    (11, 6, 1.000, 9.80), (11, 3, 1,     3.00), (11, 4, 2.000, 8.90),
    (12, 1, 2,     3.00), (12, 8, 2.000, 4.50), (12, 13, 1.000, 6.00);
