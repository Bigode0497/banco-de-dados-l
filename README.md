# banco-de-dados-l

Banco de dados relacional para gerenciamento de clientes, produtos e pedidos.

## Estrutura

O arquivo [`schema.sql`](schema.sql) contém o esquema completo do banco de dados, projetado para **PostgreSQL 14+**.

### Tabelas

| Tabela         | Descrição                                              |
|----------------|--------------------------------------------------------|
| `clientes`     | Dados cadastrais dos clientes (nome, e-mail, CPF, telefone) |
| `categorias`   | Categorias de produtos                                 |
| `produtos`     | Catálogo de produtos com preço e controle de estoque  |
| `pedidos`      | Cabeçalho dos pedidos com status e total              |
| `itens_pedido` | Linhas de pedido (produto, quantidade, preço)         |
| `enderecos`    | Endereços de entrega vinculados aos clientes          |

### Views

| View              | Descrição                                             |
|-------------------|-------------------------------------------------------|
| `resumo_pedidos`  | Visão consolidada de pedidos com cliente e itens     |

### Índices para desempenho

Todos os campos usados frequentemente em filtros (`WHERE`) e junções (`JOIN`) possuem índices dedicados:

- `clientes`: `email`, `cpf`, `nome`
- `produtos`: `categoria_id`, `nome`, `ativo`
- `pedidos`: `cliente_id`, `status`, `criado_em`
- `itens_pedido`: `pedido_id`, `produto_id`
- `enderecos`: `cliente_id`, `cep`

## Como usar

```bash
# Criar o banco e aplicar o schema
createdb banco_de_dados_l
psql -d banco_de_dados_l -f schema.sql
```