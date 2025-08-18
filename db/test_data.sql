# Script de Preparação para Testes
# Execute este arquivo antes dos testes para criar cenários específicos

# 1. Produtos com estoque baixo (para testar limite)
USE cafeteria_db;

UPDATE estoque SET quantidade = 2 WHERE produto_id = 14; -- Cheesecake
UPDATE estoque SET quantidade = 1 WHERE produto_id = 23; -- Blend Especial
UPDATE estoque SET quantidade = 0 WHERE produto_id = 16; -- Cookie (sem estoque)

# 2. Produto com nome com acentos para testar busca
INSERT IGNORE INTO categoria (categoria_id, nome, descricao) VALUES
(7, 'Especiais', 'Produtos especiais da casa');

INSERT IGNORE INTO produto (produto_id, categoria_id, nome, descricao, sku, preco, ativo) VALUES
(24, 7, 'Café com Açúcar', 'Café especial adoçado', 'ESP001', 5.50, TRUE),
(25, 7, 'Pão de Açúcar Especial', 'Pão francês com açúcar cristal', 'ESP002', 3.00, TRUE);

INSERT IGNORE INTO estoque (produto_id, quantidade) VALUES
(24, 10),
(25, 15);

# 3. Cliente de teste para conflito de email
INSERT IGNORE INTO cliente (nome, email, telefone, cpf) VALUES
('Teste Conflito', 'teste@teste.com', '(11) 99999-8888', '000.000.000-00');

COMMIT;
