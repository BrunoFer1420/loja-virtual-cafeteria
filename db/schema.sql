-- Criação do schema da Cafeteria Online
-- Execute este arquivo após criar o database no MySQL Workbench

USE cafeteria_db;

-- Tabela de clientes
CREATE TABLE IF NOT EXISTS cliente (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefone VARCHAR(20),
    cpf VARCHAR(14) UNIQUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de categorias
CREATE TABLE IF NOT EXISTS categoria (
    categoria_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) UNIQUE NOT NULL,
    descricao TEXT,
    categoria_pai_id INT NULL,
    FOREIGN KEY (categoria_pai_id) REFERENCES categoria(categoria_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de produtos
CREATE TABLE IF NOT EXISTS produto (
    produto_id INT AUTO_INCREMENT PRIMARY KEY,
    categoria_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    sku VARCHAR(50) UNIQUE NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    ativo BOOLEAN DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (categoria_id) REFERENCES categoria(categoria_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de estoque
CREATE TABLE IF NOT EXISTS estoque (
    produto_id INT PRIMARY KEY,
    quantidade INT DEFAULT 0,
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (produto_id) REFERENCES produto(produto_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de endereços
CREATE TABLE IF NOT EXISTS endereco (
    endereco_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    logradouro VARCHAR(255) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    complemento VARCHAR(100),
    bairro VARCHAR(100) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado VARCHAR(2) NOT NULL,
    cep VARCHAR(10) NOT NULL,
    tipo ENUM('cobranca', 'entrega') NOT NULL,
    principal BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (cliente_id) REFERENCES cliente(cliente_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de pedidos
CREATE TABLE IF NOT EXISTS pedido (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    endereco_entrega_id INT NOT NULL,
    endereco_cobranca_id INT NOT NULL,
    status ENUM('PENDENTE', 'CONFIRMADO', 'PREPARANDO', 'ENVIADO', 'ENTREGUE', 'CANCELADO') DEFAULT 'PENDENTE',
    total DECIMAL(10,2) DEFAULT 0.00,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES cliente(cliente_id),
    FOREIGN KEY (endereco_entrega_id) REFERENCES endereco(endereco_id),
    FOREIGN KEY (endereco_cobranca_id) REFERENCES endereco(endereco_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de itens do pedido
CREATE TABLE IF NOT EXISTS item_pedido (
    pedido_id INT,
    produto_id INT,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (pedido_id, produto_id),
    FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES produto(produto_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de pagamentos
CREATE TABLE IF NOT EXISTS pagamento (
    pagamento_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT UNIQUE NOT NULL,
    metodo ENUM('CARTAO_CREDITO', 'CARTAO_DEBITO', 'PIX', 'BOLETO') NOT NULL,
    status ENUM('PENDENTE', 'APROVADO', 'REJEITADO', 'CANCELADO') DEFAULT 'PENDENTE',
    transacao_ref VARCHAR(100),
    valor DECIMAL(10,2) NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de entrega
CREATE TABLE IF NOT EXISTS entrega (
    entrega_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT UNIQUE NOT NULL,
    transportadora VARCHAR(100),
    codigo_rastreio VARCHAR(100),
    status ENUM('PREPARANDO', 'COLETADO', 'TRANSITO', 'ENTREGUE', 'TENTATIVA_ENTREGA') DEFAULT 'PREPARANDO',
    prazo_previsto DATE,
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de cupons
CREATE TABLE IF NOT EXISTS cupom (
    cupom_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    tipo ENUM('VALOR', 'PERCENTUAL') NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    valido_de DATE NOT NULL,
    valido_ate DATE NOT NULL,
    ativo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabela de associação pedido-cupom
CREATE TABLE IF NOT EXISTS pedido_cupom (
    pedido_id INT,
    cupom_id INT,
    PRIMARY KEY (pedido_id, cupom_id),
    FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE,
    FOREIGN KEY (cupom_id) REFERENCES cupom(cupom_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Índices para melhor performance
CREATE INDEX idx_produto_nome ON produto(nome);
CREATE INDEX idx_pedido_cliente ON pedido(cliente_id);
CREATE INDEX idx_item_pedido_pedido ON item_pedido(pedido_id);
CREATE INDEX idx_endereco_cliente ON endereco(cliente_id);
CREATE INDEX idx_produto_categoria ON produto(categoria_id);
CREATE INDEX idx_produto_ativo ON produto(ativo);
CREATE INDEX idx_pedido_status ON pedido(status);
CREATE INDEX idx_pagamento_status ON pagamento(status);
CREATE INDEX idx_entrega_status ON entrega(status);

-- Trigger para calcular subtotal automaticamente
DELIMITER //
CREATE TRIGGER tr_item_pedido_subtotal
BEFORE INSERT ON item_pedido
FOR EACH ROW
BEGIN
    SET NEW.subtotal = NEW.quantidade * NEW.preco_unitario;
END//

CREATE TRIGGER tr_item_pedido_subtotal_update
BEFORE UPDATE ON item_pedido
FOR EACH ROW
BEGIN
    SET NEW.subtotal = NEW.quantidade * NEW.preco_unitario;
END//
DELIMITER ;

-- Procedure para recalcular total do pedido
DELIMITER //
CREATE PROCEDURE RecalcularTotalPedido(IN p_pedido_id INT)
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;
    
    SELECT IFNULL(SUM(subtotal), 0.00) INTO v_total
    FROM item_pedido
    WHERE pedido_id = p_pedido_id;
    
    UPDATE pedido 
    SET total = v_total 
    WHERE pedido_id = p_pedido_id;
END//
DELIMITER ;

-- Trigger para atualizar total do pedido automaticamente
DELIMITER //
CREATE TRIGGER tr_atualizar_total_insert
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    CALL RecalcularTotalPedido(NEW.pedido_id);
END//

CREATE TRIGGER tr_atualizar_total_update
AFTER UPDATE ON item_pedido
FOR EACH ROW
BEGIN
    CALL RecalcularTotalPedido(NEW.pedido_id);
END//

CREATE TRIGGER tr_atualizar_total_delete
AFTER DELETE ON item_pedido
FOR EACH ROW
BEGIN
    CALL RecalcularTotalPedido(OLD.pedido_id);
END//
DELIMITER ;

-- Trigger para atualizar estoque quando item é inserido
DELIMITER //
CREATE TRIGGER tr_estoque_insert
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE estoque 
    SET quantidade = quantidade - NEW.quantidade
    WHERE produto_id = NEW.produto_id;
END//
DELIMITER ;

COMMIT;
