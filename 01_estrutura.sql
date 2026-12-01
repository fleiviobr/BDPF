-- 01_estrutura.sql
-- Criação das tabelas, na ordem das dependências.

CREATE TABLE categoria (
    id_categoria INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome         VARCHAR(40) NOT NULL UNIQUE                       -- RN01
);

CREATE TABLE fornecedor (
    id_fornecedor INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome          VARCHAR(80) NOT NULL,
    telefone      VARCHAR(15) NOT NULL UNIQUE,
    cidade        VARCHAR(60) NOT NULL
);

CREATE TABLE produto (
    id_produto     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(60)   NOT NULL UNIQUE,
    unidade_medida VARCHAR(4)    NOT NULL
        CONSTRAINT ck_produto_unidade CHECK (unidade_medida IN ('KG', 'UN', 'MACO')),  -- RN04
    preco_venda    NUMERIC(8,2)  NOT NULL
        CONSTRAINT ck_produto_preco CHECK (preco_venda > 0),                           -- RN04
    qtd_estoque    NUMERIC(10,3) NOT NULL DEFAULT 0
        CONSTRAINT ck_produto_estoque CHECK (qtd_estoque >= 0),                        -- RN05
    id_categoria   INTEGER NOT NULL                                                    -- RN02
        REFERENCES categoria (id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE,
    id_fornecedor  INTEGER                                                             -- RN03
        REFERENCES fornecedor (id_fornecedor) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE venda (
    id_venda        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data_hora       TIMESTAMP(0) NOT NULL DEFAULT now(),
    forma_pagamento VARCHAR(8)   NOT NULL
        CONSTRAINT ck_venda_pagamento
        CHECK (forma_pagamento IN ('DINHEIRO', 'PIX', 'DEBITO', 'CREDITO'))            -- RN08
);

-- Tabela associativa do N:N venda x produto
CREATE TABLE item_venda (
    id_venda       INTEGER NOT NULL
        REFERENCES venda (id_venda) ON DELETE CASCADE ON UPDATE CASCADE,               -- RN09
    id_produto     INTEGER NOT NULL
        REFERENCES produto (id_produto) ON DELETE RESTRICT ON UPDATE CASCADE,          -- RN09
    quantidade     NUMERIC(10,3) NOT NULL
        CONSTRAINT ck_item_quantidade CHECK (quantidade > 0),                          -- RN06
    preco_unitario NUMERIC(8,2)  NOT NULL
        CONSTRAINT ck_item_preco CHECK (preco_unitario > 0),                           -- RN07
    PRIMARY KEY (id_venda, id_produto)                                                 -- RN06
);
