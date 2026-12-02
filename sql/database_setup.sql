
-- ==============================================================================
-- 1. DDL - CRIAÇÃO DAS TABELAS
-- ==============================================================================

-- Tabela CATEGORIA
DROP TABLE IF EXISTS CATEGORIA;
CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Tabela MARCA
DROP TABLE IF EXISTS MARCA;
CREATE TABLE MARCA (
    id_marca INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Tabela CLIENTE (B2C, apenas Pessoa Física)
-- Nota: O dicionário não forneceu telefone. Usaremos NULL ou um padrão.
DROP TABLE IF EXISTS CLIENTE;
CREATE TABLE CLIENTE (
    cpf CHAR(11) PRIMARY KEY, -- Tipo CHAR para manter zeros à esquerda
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(15), 
    data_nascimento DATE NOT NULL
) ENGINE=InnoDB;

-- Tabela ENDERECO (Entidade Fraca de CLIENTE)
DROP TABLE IF EXISTS ENDERECO;
CREATE TABLE ENDERECO (
    cliente_cpf CHAR(11) NOT NULL,
    rotulo VARCHAR(30) NOT NULL,
    cep CHAR(9) NOT NULL,
    logradouro_num VARCHAR(150) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    uf CHAR(2) NOT NULL,
    PRIMARY KEY (cliente_cpf, rotulo),
    CONSTRAINT fk_endereco_cliente FOREIGN KEY (cliente_cpf) 
        REFERENCES CLIENTE(cpf) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Tabela PRODUTO
DROP TABLE IF EXISTS PRODUTO;
CREATE TABLE PRODUTO (
    codigo INT PRIMARY KEY,
    nome_modelo VARCHAR(100) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL,
    categoria_id INT NOT NULL,
    marca_id INT NOT NULL,
    CONSTRAINT chk_estoque_positivo CHECK (estoque >= 0),
    CONSTRAINT chk_preco_positivo CHECK (preco >= 0),
    CONSTRAINT fk_produto_categoria FOREIGN KEY (categoria_id) 
        REFERENCES CATEGORIA(id_categoria),
    CONSTRAINT fk_produto_marca FOREIGN KEY (marca_id) 
        REFERENCES MARCA(id_marca)
) ENGINE=InnoDB;

-- Tabela PEDIDO
DROP TABLE IF EXISTS PEDIDO;
CREATE TABLE PEDIDO (
    numero INT PRIMARY KEY,
    data_compra DATE NOT NULL,
    situacao VARCHAR(20) NOT NULL,
    cliente_cpf CHAR(11) NOT NULL,
    endereco_rotulo VARCHAR(30) NOT NULL,
    CONSTRAINT chk_situacao CHECK (situacao IN ('Pendente', 'Processando', 'Enviado', 'Concluída')),
    -- FK Composta referenciando o Endereço específico do Cliente
    CONSTRAINT fk_pedido_endereco FOREIGN KEY (cliente_cpf, endereco_rotulo) 
        REFERENCES ENDERECO(cliente_cpf, rotulo)
) ENGINE=InnoDB;

-- Tabela ITENS_PEDIDO (Tabela Associativa N:M)
DROP TABLE IF EXISTS ITENS_PEDIDO;
CREATE TABLE ITENS_PEDIDO (
    pedido_numero INT NOT NULL,
    produto_codigo INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL, -- Preço histórico congelado no momento da compra
    PRIMARY KEY (pedido_numero, produto_codigo),
    CONSTRAINT chk_qtd_positiva CHECK (quantidade > 0),
    CONSTRAINT fk_item_pedido FOREIGN KEY (pedido_numero) 
        REFERENCES PEDIDO(numero) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (produto_codigo) 
        REFERENCES PRODUTO(codigo)
) ENGINE=InnoDB;


-- ==============================================================================
-- 2. DML - CARGA DE DADOS (INSERTs)
-- ==============================================================================

-- 2.1 CATEGORIAS
INSERT INTO CATEGORIA (id_categoria, nome) VALUES
(1, 'Smartphones'), (2, 'Notebooks'), (3, 'Áudio'), 
(4, 'Monitores'), (5, 'Smartwatches'), (6, 'Tablets');

-- 2.2 MARCAS
INSERT INTO MARCA (id_marca, nome) VALUES
(1, 'Apple'), (2, 'Samsung'), (3, 'Asus'), (4, 'Dell'), 
(5, 'LG'), (6, 'Sony'), (7, 'JBL'), (8, 'Garmin');

-- 2.3 CLIENTES
INSERT INTO CLIENTE (cpf, nome, email, telefone, data_nascimento) VALUES
('11122233344', 'Ana Laura Silva', 'ana@email.com', NULL, '1990-05-14'),
('55566677788', 'Carlos Costa', 'carlos@email.com', NULL, '1985-10-22'),
('99988877766', 'Beatriz Souza', 'beatriz@email.com', NULL, '1998-03-08'),
('44455566677', 'Daniel Oliveira', 'daniel@email.com', NULL, '1979-12-01'),
('22233344455', 'Fernanda Lima', 'fernanda@email.com', NULL, '2001-07-19'),
('12312312399', 'Roberto Alves', 'roberto@email.com', NULL, '1993-09-30'),
('98798798711', 'Camila Martins', 'camila@email.com', NULL, '1988-11-12'),
('45645645688', 'Lucas Pereira', 'lucas@email.com', NULL, '1995-02-25'),
('78978978977', 'Juliana Castro', 'juliana@email.com', NULL, '1982-08-04');

-- 2.4 ENDEREÇOS
INSERT INTO ENDERECO (cliente_cpf, rotulo, cep, logradouro_num, cidade, uf) VALUES
('11122233344', 'Casa', '25800-000', 'Rua das Flores, 123', 'Três Rios', 'RJ'),
('55566677788', 'Casa', '01000-000', 'Av. Paulista, 1000', 'São Paulo', 'SP'),
('99988877766', 'Casa', '30140-071', 'Rua da Bahia, 500', 'Belo Horizonte', 'MG'),
('44455566677', 'Sítio', '80020-310', 'Estr. da Prata, 10', 'Curitiba', 'PR'),
('22233344455', 'Casa', '90010-001', 'Av. Borges, 800', 'Porto Alegre', 'RS'),
('12312312399', 'Apto', '20040-002', 'Av. Rio Branco, 156', 'Rio de Janeiro', 'RJ'),
('98798798711', 'Casa', '32210-000', 'Rua Tapajós, 55', 'Contagem', 'MG'),
('45645645688', 'Casa', '80240-031', 'Av. Sete, 2000', 'Curitiba', 'PR'),
('78978978977', 'Trabalho', '90480-000', 'Av. Carlos Gomes, 400', 'Porto Alegre', 'RS');

-- 2.5 PRODUTOS (30 Itens)
INSERT INTO PRODUTO (codigo, nome_modelo, preco, estoque, categoria_id, marca_id) VALUES
(101, 'iPhone 15 Pro', 7299.00, 15, 1, 1), (102, 'iPhone 24', 4599.00, 20, 1, 1),
(103, 'Galaxy S24 Ultra', 8199.00, 10, 1, 2), (104, 'Galaxy Z Fold 5', 11999.00, 5, 1, 2),
(105, 'Zenfone 10', 3899.00, 8, 1, 3),
(201, 'MacBook Pro M3', 15499.00, 8, 2, 1), (202, 'Dell XPS 13', 10599.00, 10, 2, 4),
(203, 'ROG Zephyrus G14', 12999.00, 6, 2, 3), (204, 'LG Gram 15', 8599.00, 14, 2, 5),
(205, 'Dell Inspiron 15', 3499.00, 30, 2, 4),
(301, 'AirPods Pro 2', 2199.00, 25, 3, 1), (302, 'Galaxy Buds 2 Pro', 1099.00, 30, 3, 2),
(303, 'Sony WH-1000XM5', 2599.00, 18, 3, 6), (304, 'JBL Flip 6', 599.00, 40, 3, 7),
(305, 'Charge 5 Essential', 899.00, 28, 3, 7),
(501, 'Monitor UltraSharp 27"', 3299.00, 12, 4, 4), (502, 'Odyssey G9', 9599.00, 5, 4, 2),
(503, 'UltraGear 27" 144Hz', 1899.00, 18, 4, 5), (504, 'Pro Display XDR', 45999.00, 2, 4, 1),
(505, 'Smart Monitor M8', 2599.00, 15, 4, 2),
(601, 'Apple Watch Series 9', 3999.00, 20, 5, 1), (602, 'Galaxy Watch 6', 1799.00, 25, 5, 2),
(603, 'Forerunner 265', 3599.00, 12, 5, 8), (604, 'Fenix 7 Pro', 6599.00, 7, 5, 8),
(605, 'Apple Watch SE', 2199.00, 22, 5, 1),
(701, 'iPad Pro 12.9"', 9599.00, 10, 6, 1), (702, 'iPad Air 5', 5499.00, 15, 6, 1),
(703, 'Galaxy Tab S9 Ultra', 8199.00, 8, 6, 2), (704, 'Galaxy Tab A8', 1299.00, 35, 6, 2),
(705, 'ROG Flow Z13', 14599.00, 4, 6, 3);

-- 2.6 PEDIDOS
-- Nota: Os CPFs que estavam em branco no PDF foram deduzidos pelo endereço/sobrenome.
-- 1004 (Sítio) = Daniel Oliveira
-- 1006 (Apto) = Roberto Alves
-- 1008 (Casa) = Lucas Pereira
-- 1010 (Trabalho) = Juliana Castro
INSERT INTO PEDIDO (numero, data_compra, situacao, cliente_cpf, endereco_rotulo) VALUES
(1001, '2026-11-01', 'Concluída', '11122233344', 'Casa'),
(1002, '2026-11-02', 'Enviado', '55566677788', 'Casa'),
(1003, '2026-11-03', 'Concluída', '99988877766', 'Casa'),
(1004, '2026-11-03', 'Pendente', '44455566677', 'Sítio'),
(1005, '2026-11-04', 'Concluída', '22233344455', 'Casa'),
(1006, '2026-11-04', 'Enviado', '12312312399', 'Apto'),
(1007, '2026-11-05', 'Concluída', '98798798711', 'Casa'),
(1008, '2026-11-05', 'Processando', '45645645688', 'Casa'),
(1009, '2026-11-06', 'Concluída', '78978978977', 'Trabalho'),
(1010, '2026-11-06', 'Pendente', '78978978977', 'Trabalho');

-- 2.7 ITENS DO PEDIDO (Tabela Associativa)
-- O preço unitário é puxado da tabela PRODUTO no momento da compra
INSERT INTO ITENS_PEDIDO (pedido_numero, produto_codigo, quantidade, preco_unitario) VALUES
(1001, 101, 1, 7299.00),
(1002, 201, 1, 15499.00), (1002, 302, 1, 1099.00),
(1003, 301, 2, 2199.00),
(1004, 502, 1, 9599.00),
(1005, 501, 1, 3299.00),
(1006, 602, 1, 1799.00), (1006, 605, 2, 2199.00),
(1007, 703, 1, 8199.00),
(1008, 202, 1, 10599.00), (1008, 705, 1, 14599.00),
(1009, 601, 1, 3999.00),
(1010, 303, 3, 2599.00);

-- Reabilita checagem de FK
SET FOREIGN_KEY_CHECKS = 1;
