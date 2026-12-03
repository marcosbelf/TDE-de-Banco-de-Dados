DROP DATABASE IF EXISTS loja_perifericos;
CREATE DATABASE loja_perifericos;
USE loja_perifericos;

-- 1. TABELAS E RESTRIÇÕES DE INTEGRIDADE
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    cidade VARCHAR(60) DEFAULT 'São Luís',
    PRIMARY KEY (id_cliente)
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    preco DECIMAL(10, 2) NOT NULL CHECK (preco > 0),
    estoque INT NOT NULL DEFAULT 0 CHECK (estoque >= 0),
    PRIMARY KEY (id_produto)
);

CREATE TABLE vendas (
    id_venda INT AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    valor_total DECIMAL(10, 2) NOT NULL,
    data_venda DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_venda),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

CREATE TABLE log_alteracao_preco (
    id_log INT AUTO_INCREMENT,
    id_produto INT NOT NULL,
    preco_antigo DECIMAL(10, 2),
    preco_novo DECIMAL(10, 2),
    data_alteracao DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_log)
);
