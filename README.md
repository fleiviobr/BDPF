# Projeto Final BD1, Banca de Verduras

Banco de dados para o gerenciamento de uma banca de verduras, usado somente pelo dono.
Projeto final de Banco de Dados I, IFSP Campus Birigui.

- **Versão do PostgreSQL:** 18
- **Ferramenta cliente:** psql (também funciona no pgAdmin, abrindo cada arquivo no Query Tool)
- **Diagramas:** brModelo 3, na pasta `diagramas/`

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `relatorio.pdf` | Identificação, requisitos, regras de negócio, DER, modelo físico, dicionário de dados, decisões, limitações e evidências |
| `diagramas/` | DER conceitual e modelo físico em PNG e no formato editável do brModelo (`.brM3`) |
| `01_estrutura.sql` | Criação das tabelas e restrições |
| `02_alteracoes.sql` | Alterações estruturais (ALTER TABLE) |
| `03_dados.sql` | Carga inicial de dados fictícios |
| `04_consultas.sql` | As 12 consultas comentadas |
| `05_manipulacao.sql` | Atualizações e exclusões com consultas de conferência |
| `06_testes_integridade.sql` | Testes intencionalmente inválidos, para execução individual |
| `99_limpeza.sql` | Exclusão das tabelas (destrutivo, só no ambiente de testes) |

## 1. Criar e conectar ao banco

```
psql -U postgres -c "CREATE DATABASE banca;"
psql -U postgres -d banca
```

## 2. Ordem de execução

Dentro do psql conectado ao banco `banca`:

```
\i 01_estrutura.sql
\i 02_alteracoes.sql
\i 03_dados.sql
\i 04_consultas.sql
\i 05_manipulacao.sql
```

Os testes de `06_testes_integridade.sql` são executados separadamente, um comando de cada vez, sobre a carga inicial (após 01, 02 e 03). Todos devem ser rejeitados e nenhum altera o banco.

## 3. Estado de referência das consultas

As consultas Q01 a Q12 (`04_consultas.sql`) devem ser executadas sobre a carga inicial, logo após o 03 e antes do 05. O 05 altera preços e estoques e exclui registros, o que muda os resultados.

## 4. Reiniciar o projeto

```
\i 99_limpeza.sql
```

**Atenção:** o 99 é destrutivo e deve ser usado só no ambiente de testes. Depois dele, execute de novo 01, 02 e 03. Outra opção é `DROP DATABASE banca;` e voltar ao passo 1.

Os ids são gerados por IDENTITY e o 03 depende de eles começarem em 1, por isso a carga deve ser feita sempre em tabelas recém-criadas.
