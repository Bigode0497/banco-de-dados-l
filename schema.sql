-- Banco de Dados - Schema
-- Estrutura de banco de dados relacional com foco em desempenho

-- ============================================================
-- Tabela: clientes
-- Armazena informações dos clientes
-- ============================================================
CREATE TABLE clientes (
    id          SERIAL PRIMARY KEY,
    nome        VARCHAR(100)        NOT NULL,
    email       VARCHAR(150)        NOT NULL UNIQUE,
    cpf         CHAR(11)            NOT NULL UNIQUE,
    telefone    VARCHAR(20),
    criado_em   TIMESTAMP           NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMP         NOT NULL DEFAULT NOW()
);

-- email e cpf já possuem índices criados automaticamente pelas restrições UNIQUE
CREATE INDEX idx_clientes_nome ON clientes (nome);

-- ============================================================
-- Tabela: categorias
-- Categorias de produtos
-- ============================================================
CREATE TABLE categorias (
    id          SERIAL PRIMARY KEY,
    nome        VARCHAR(80)         NOT NULL UNIQUE,
    descricao   TEXT
);

-- ============================================================
-- Tabela: produtos
-- Catálogo de produtos disponíveis
-- ============================================================
CREATE TABLE produtos (
    id              SERIAL PRIMARY KEY,
    categoria_id    INT             NOT NULL REFERENCES categorias (id),
    nome            VARCHAR(150)    NOT NULL,
    descricao       TEXT,
    preco           NUMERIC(10, 2)  NOT NULL CHECK (preco >= 0),
    estoque         INT             NOT NULL DEFAULT 0 CHECK (estoque >= 0),
    ativo           BOOLEAN         NOT NULL DEFAULT TRUE,
    criado_em       TIMESTAMP       NOT NULL DEFAULT NOW(),
    atualizado_em   TIMESTAMP       NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_produtos_categoria ON produtos (categoria_id);
CREATE INDEX idx_produtos_nome       ON produtos (nome);
CREATE INDEX idx_produtos_ativo      ON produtos (ativo);

-- ============================================================
-- Tabela: pedidos
-- Cabeçalho dos pedidos realizados pelos clientes
-- ============================================================
CREATE TABLE pedidos (
    id              SERIAL PRIMARY KEY,
    cliente_id      INT             NOT NULL REFERENCES clientes (id),
    status          VARCHAR(30)     NOT NULL DEFAULT 'pendente'
                        CHECK (status IN ('pendente', 'confirmado', 'enviado', 'entregue', 'cancelado')),
    total           NUMERIC(12, 2)  NOT NULL DEFAULT 0 CHECK (total >= 0),
    criado_em       TIMESTAMP       NOT NULL DEFAULT NOW(),
    atualizado_em   TIMESTAMP       NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_pedidos_cliente  ON pedidos (cliente_id);
CREATE INDEX idx_pedidos_status   ON pedidos (status);
CREATE INDEX idx_pedidos_criado   ON pedidos (criado_em DESC);

-- ============================================================
-- Tabela: itens_pedido
-- Linhas de cada pedido (produto + quantidade + preço unitário)
-- ============================================================
CREATE TABLE itens_pedido (
    id              SERIAL PRIMARY KEY,
    pedido_id       INT             NOT NULL REFERENCES pedidos (id) ON DELETE CASCADE,
    produto_id      INT             NOT NULL REFERENCES produtos (id),
    quantidade      INT             NOT NULL CHECK (quantidade > 0),
    preco_unitario  NUMERIC(10, 2)  NOT NULL CHECK (preco_unitario >= 0),
    subtotal        NUMERIC(12, 2)  GENERATED ALWAYS AS (quantidade * preco_unitario) STORED
);

CREATE INDEX idx_itens_pedido_pedido   ON itens_pedido (pedido_id);
CREATE INDEX idx_itens_pedido_produto  ON itens_pedido (produto_id);

-- ============================================================
-- Tabela: enderecos
-- Endereços de entrega vinculados a clientes
-- ============================================================
CREATE TABLE enderecos (
    id              SERIAL PRIMARY KEY,
    cliente_id      INT             NOT NULL REFERENCES clientes (id) ON DELETE CASCADE,
    logradouro      VARCHAR(200)    NOT NULL,
    numero          VARCHAR(20)     NOT NULL,
    complemento     VARCHAR(100),
    bairro          VARCHAR(100)    NOT NULL,
    cidade          VARCHAR(100)    NOT NULL,
    estado          CHAR(2)         NOT NULL,
    cep             CHAR(8)         NOT NULL,
    principal       BOOLEAN         NOT NULL DEFAULT FALSE
);

CREATE INDEX idx_enderecos_cliente ON enderecos (cliente_id);
CREATE INDEX idx_enderecos_cep     ON enderecos (cep);

-- ============================================================
-- View: resumo_pedidos
-- Visão consolidada de pedidos com total de itens
-- ============================================================
CREATE VIEW resumo_pedidos AS
SELECT
    p.id            AS pedido_id,
    c.nome          AS cliente,
    c.email         AS email_cliente,
    p.status,
    COUNT(i.id)     AS qtd_itens,
    p.total,
    p.criado_em
FROM pedidos p
JOIN clientes      c ON c.id = p.cliente_id
LEFT JOIN itens_pedido i ON i.pedido_id = p.id
GROUP BY p.id, c.nome, c.email, p.status, p.total, p.criado_em;
