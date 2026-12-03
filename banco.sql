--SQL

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

-- Dados iniciais
INSERT INTO clientes (nome, cpf, email, cidade) VALUES
('Lucas Ferreira', '12345678901', 'lucas@email.com', 'São Luís'),
('Mariana Costa', '23456789012', 'mariana@email.com', 'São Luís'),
('Pedro Henrique', '34567890123', 'pedro@email.com', 'Imperatriz');

INSERT INTO produtos (nome, categoria, preco, estoque) VALUES
('Mouse Gamer RGB', 'Periféricos', 120.00, 15),
('Teclado Mecânico', 'Periféricos', 280.00, 10),
('Headset 7.1', 'Áudio', 220.00, 8),
('Monitor 24 Pol', 'Monitores', 850.00, 5);

-- 2. VISÕES (VIEWS)
CREATE VIEW vw_clientes_publico AS
SELECT id_cliente, nome, email, cidade
FROM clientes;

CREATE VIEW vw_relatorio_vendas AS
SELECT 
    v.id_venda,
    c.nome AS cliente,
    p.nome AS produto,
    p.categoria,
    v.quantidade,
    v.valor_total,
    v.data_venda
FROM vendas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN produtos p ON v.id_produto = p.id_produto;

-- 3. FUNÇÃO E PROCEDIMENTO ARMAZENADO
DELIMITER //

CREATE FUNCTION fn_aplicar_desconto(p_valor DECIMAL(10, 2))
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    IF p_valor >= 300.00 THEN
        RETURN p_valor * 0.90;
    ELSE
        RETURN p_valor;
    END IF;
END //

CREATE PROCEDURE sp_registrar_venda(
    IN p_id_cliente INT,
    IN p_id_produto INT,
    IN p_qtd INT,
    OUT p_total_final DECIMAL(10, 2)
)
BEGIN
    DECLARE v_preco DECIMAL(10, 2);
    DECLARE v_subtotal DECIMAL(10, 2);

    SELECT preco INTO v_preco
    FROM produtos
    WHERE id_produto = p_id_produto;

    SET v_subtotal = v_preco * p_qtd;
    SET p_total_final = fn_aplicar_desconto(v_subtotal);

    INSERT INTO vendas (id_cliente, id_produto, quantidade, valor_total)
    VALUES (p_id_cliente, p_id_produto, p_qtd, p_total_final);
END //

-- 4. GATILHOS (TRIGGERS)
CREATE TRIGGER trg_verifica_estoque
BEFORE INSERT ON vendas
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;

    SELECT estoque INTO v_estoque_atual
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF v_estoque_atual < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: estoque insuficiente para realizar a venda.';
    END IF;
END //

CREATE TRIGGER trg_baixa_estoque
AFTER INSERT ON vendas
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;
END //

CREATE TRIGGER trg_auditoria_preco
AFTER UPDATE ON produtos
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO log_alteracao_preco (id_produto, preco_antigo, preco_novo)
        VALUES (NEW.id_produto, OLD.preco, NEW.preco);
    END IF;
END //

DELIMITER ;

-- 5. TRANSAÇÕES (ACID, SAVEPOINT E ROLLBACK)
START TRANSACTION;
    CALL sp_registrar_venda(1, 1, 2, @total1);
    SAVEPOINT primeira_venda;

    CALL sp_registrar_venda(2, 4, 1, @total_errado);
    ROLLBACK TO SAVEPOINT primeira_venda;

    CALL sp_registrar_venda(2, 2, 2, @total2);
COMMIT;

-- 6. CONSULTAS AVANÇADAS E OTIMIZAÇÃO
CREATE INDEX idx_produto_categoria ON produtos(categoria);

SELECT 
    c.nome AS cliente,
    COUNT(v.id_venda) AS qtd_compras,
    SUM(v.valor_total) AS total_gasto
FROM clientes c
INNER JOIN vendas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nome
HAVING SUM(v.valor_total) > 200.00
ORDER BY total_gasto DESC;

SELECT c.nome, c.email
FROM clientes c
LEFT OUTER JOIN vendas v ON c.id_cliente = v.id_cliente
WHERE v.id_venda IS NULL;

EXPLAIN SELECT * FROM produtos WHERE categoria = 'Periféricos';
ANALYZE TABLE vendas;
OPTIMIZE TABLE vendas;
