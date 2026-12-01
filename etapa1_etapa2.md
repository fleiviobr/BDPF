# Projeto Final BD1, Banca de Verduras

## Etapa 1, Tema e requisitos textuais

### Tema e problema
Banco de dados para o controle de uma banca de verduras, legumes e frutas. Hoje o dono anota as vendas em caderno e não sabe com precisão quanto vendeu no dia, quais produtos saem mais e quais estão acabando. O banco deve registrar os produtos, seus preços e estoques, os fornecedores e as vendas realizadas.

### Usuários
O único usuário é o dono da banca, que também é quem vende. Não há funcionários, então o banco não guarda usuários, logins ou permissões.

### Limites do banco
- As vendas são de balcão e anônimas, o banco não cadastra clientes nem controla venda fiado.
- O banco não registra as compras feitas ao fornecedor (notas, entradas de mercadoria). O estoque é ajustado diretamente no produto.
- O banco não emite nota fiscal nem controla caixa (abertura, sangria, troco).

### Elementos e informações
- **Categoria**: código e nome (ex.: Folhas, Legumes, Frutas, Temperos).
- **Fornecedor**: código, nome, telefone e cidade.
- **Produto**: código, nome, unidade de medida (KG, UN ou MACO), preço de venda e quantidade em estoque.
- **Venda**: código, data e hora e forma de pagamento.
- **Item da venda**: quantidade vendida e preço unitário praticado naquela venda.

### Relacionamentos
Cada produto pertence a exatamente uma categoria, e uma categoria pode ter nenhum ou vários produtos. Um produto pode ter um fornecedor principal ou nenhum (quando o dono compra na feira ou colhe na própria horta), e um fornecedor pode fornecer nenhum ou vários produtos. Uma venda contém um ou vários produtos, e o mesmo produto pode aparecer em várias vendas. Para cada produto vendido são registrados a quantidade e o preço unitário daquele momento.

### Regras de negócio
- **RN01**: O nome da categoria é obrigatório e único.
- **RN02**: Todo produto pertence a uma única categoria.
- **RN03**: O fornecedor do produto é opcional. Ao excluir um fornecedor, seus produtos ficam sem fornecedor.
- **RN04**: A unidade de medida do produto só pode ser KG, UN ou MACO, e o preço de venda deve ser maior que zero.
- **RN05**: O estoque do produto nunca pode ser negativo.
- **RN06**: Uma venda deve conter pelo menos um item, e um mesmo produto aparece no máximo uma vez em cada venda. A quantidade vendida deve ser maior que zero.
- **RN07**: O preço unitário é gravado no item no momento da venda. Mudar o preço do produto depois não altera vendas antigas.
- **RN08**: A forma de pagamento só pode ser dinheiro, pix, débito ou crédito.
- **RN09**: Não é permitido excluir produto ou categoria que já tenha vendas ou produtos vinculados. Ao excluir uma venda, seus itens são excluídos junto.

### Perguntas que o banco deve responder
- **P1**: Quais produtos estão com estoque baixo?
- **P2**: Quanto foi faturado em cada forma de pagamento?
- **P3**: Quais são os produtos mais vendidos?
- **P4**: Quais produtos nunca foram vendidos?
- **P5**: Qual é o valor médio de uma venda (ticket médio)?
- **P6**: Quanto cada categoria faturou no período?

## Etapa 2, DER conceitual (para desenhar no brModelo)

Notação: Peter Chen, como no brModelo. Atributo identificador em **negrito** (bolinha preenchida no brModelo).

### Entidades

| Entidade | Atributos |
|---|---|
| Categoria | **id_categoria**, nome |
| Fornecedor | **id_fornecedor**, nome, telefone, cidade |
| Produto | **id_produto**, nome, unidade_medida, preco_venda, qtd_estoque, estoque_minimo, ativo |
| Venda | **id_venda**, data_hora, forma_pagamento |

### Relacionamentos

Notação de Heuser, a do brModelo: a cardinalidade escrita junto a uma entidade diz com quantas instâncias dela cada instância do outro lado se relaciona.

| Relacionamento | Junto a | Card. | Junto a | Card. | Atributos |
|---|---|---|---|---|---|
| pertence | Categoria | (1,1) | Produto | (0,N) | |
| fornece | Fornecedor | (0,1) | Produto | (0,N) | |
| contém | Produto | (1,N) | Venda | (0,N) | quantidade, preco_unitario |

Leitura: cada produto pertence a uma única categoria (1,1), e cada categoria tem de 0 a N produtos. Cada produto tem no máximo um fornecedor (0,1), e cada fornecedor fornece de 0 a N produtos. Cada venda contém de 1 a N produtos, e cada produto aparece em 0 a N vendas.

Arquivos: `diagramas/der_conceitual.brM3` (editável no brModelo 3) e `diagramas/der_conceitual.png`.

### Decisões de modelagem
- O valor total da venda não é atributo, ele é calculado somando quantidade x preco_unitario dos itens. Guardar o total criaria redundância que pode ficar inconsistente.
- O relacionamento N:N "contém" é exigido pelo domínio (uma venda tem vários produtos e um produto é vendido várias vezes) e no modelo físico vira a tabela associativa item_venda.
- Quantidade é decimal porque produtos em KG são vendidos fracionados (ex.: 0,750 kg de tomate).
