# Etapa 3, Modelo físico (PostgreSQL 18)

## Esquema

```
categoria (id_categoria PK, nome UQ)
fornecedor (id_fornecedor PK, nome, telefone UQ, cidade)
produto (id_produto PK, nome UQ, unidade_medida, preco_venda, qtd_estoque,
         estoque_minimo, ativo,
         id_categoria FK -> categoria, id_fornecedor FK -> fornecedor)
venda (id_venda PK, data_hora, forma_pagamento)
item_venda (id_venda PK FK -> venda, id_produto PK FK -> produto,
            quantidade, preco_unitario)
```

As colunas `estoque_minimo` e `ativo` de produto são criadas pelo script `02_alteracoes.sql` (ALTER TABLE) e fazem parte da versão final do modelo.

## Dicionário de dados

### categoria
| Coluna | Descrição | Tipo | Obrig. | Padrão | Restrições |
|---|---|---|---|---|---|
| id_categoria | Código da categoria | INTEGER identity | Sim | gerado | PK |
| nome | Nome da categoria | VARCHAR(40) | Sim | | UNIQUE (RN01) |

### fornecedor
| Coluna | Descrição | Tipo | Obrig. | Padrão | Restrições |
|---|---|---|---|---|---|
| id_fornecedor | Código do fornecedor | INTEGER identity | Sim | gerado | PK |
| nome | Nome do sítio, horta ou distribuidora | VARCHAR(80) | Sim | | |
| telefone | Telefone de contato | VARCHAR(20) | Sim | | UNIQUE (era 15, ampliado no 02) |
| cidade | Cidade do fornecedor | VARCHAR(60) | Sim | | |

### produto
| Coluna | Descrição | Tipo | Obrig. | Padrão | Restrições |
|---|---|---|---|---|---|
| id_produto | Código do produto | INTEGER identity | Sim | gerado | PK |
| nome | Nome do produto | VARCHAR(60) | Sim | | UNIQUE |
| unidade_medida | Como o produto é vendido | VARCHAR(4) | Sim | | CHECK IN ('KG','UN','MACO') (RN04) |
| preco_venda | Preço atual por unidade de medida | NUMERIC(8,2) | Sim | | CHECK > 0 (RN04) |
| qtd_estoque | Quantidade disponível | NUMERIC(10,3) | Sim | 0 | CHECK >= 0 (RN05) |
| estoque_minimo | Quantidade que dispara reposição | NUMERIC(10,3) | Sim | 0 | CHECK >= 0 (criada no 02) |
| ativo | Se o produto ainda é vendido | BOOLEAN | Sim | TRUE | (criada no 02) |
| id_categoria | Categoria do produto | INTEGER | Sim | | FK categoria, ON DELETE RESTRICT (RN02, RN09) |
| id_fornecedor | Fornecedor principal | INTEGER | Não | | FK fornecedor, ON DELETE SET NULL (RN03) |

### venda
| Coluna | Descrição | Tipo | Obrig. | Padrão | Restrições |
|---|---|---|---|---|---|
| id_venda | Código da venda | INTEGER identity | Sim | gerado | PK |
| data_hora | Momento da venda | TIMESTAMP(0) | Sim | now() | |
| forma_pagamento | Meio de pagamento | VARCHAR(8) | Sim | | CHECK IN ('DINHEIRO','PIX','DEBITO','CREDITO') (RN08) |

### item_venda (associativa)
| Coluna | Descrição | Tipo | Obrig. | Padrão | Restrições |
|---|---|---|---|---|---|
| id_venda | Venda a que o item pertence | INTEGER | Sim | | PK, FK venda, ON DELETE CASCADE (RN09) |
| id_produto | Produto vendido | INTEGER | Sim | | PK, FK produto, ON DELETE RESTRICT (RN09) |
| quantidade | Quantidade vendida | NUMERIC(10,3) | Sim | | CHECK > 0 (RN06) |
| preco_unitario | Preço praticado nesta venda | NUMERIC(8,2) | Sim | | CHECK > 0 (RN07) |

Todas as chaves estrangeiras usam ON UPDATE CASCADE. Como as chaves são geradas por identity, a atualização de chave não ocorre na prática, e a cascata só evita órfãos caso aconteça.

## Decisões e justificativas
- **Identity em vez de SERIAL**: é a forma padrão do SQL e recomendada nas versões atuais do PostgreSQL.
- **NUMERIC e não REAL**: valores monetários e pesos precisam de precisão exata. NUMERIC(10,3) aceita gramas (0,750 kg).
- **PK composta em item_venda (id_venda, id_produto)**: impede o mesmo produto duas vezes na mesma venda (RN06). Para vender mais, aumenta a quantidade do item.
- **CASCADE só de venda para item_venda**: o item não existe sem a venda. Excluir a venda (lançada por engano) deve levar os itens junto.
- **RESTRICT de produto e categoria**: apagar um produto vendido destruiria o histórico de vendas. Para tirar um produto de linha, marca-se `ativo = FALSE`, por isso a coluna foi criada.
- **SET NULL de fornecedor**: o fornecedor é opcional (RN03). Se ele deixa de existir, o produto continua sendo vendido.
- **Valor total da venda não é coluna**: é sempre calculado por SUM(quantidade * preco_unitario), evitando redundância.

## Regras não implementadas no banco
- **RN06, venda com pelo menos um item**: a venda é inserida antes dos itens, então uma restrição comum não consegue exigir isso. Exigiria trigger com verificação adiada, fora do conteúdo de BD1. Fica a cargo de quem registra a venda.
- **Baixa automática do estoque**: vender não diminui `qtd_estoque` sozinho, pois isso também exigiria trigger. A baixa é feita com UPDATE (demonstrado em 05_manipulacao.sql), e o CHECK de RN05 impede que o estoque fique negativo.
- **Preço do item igual ao preço do produto**: não é exigido de propósito (RN07), o preço do item é histórico.
