-- Dados iniciais para a Cafeteria Online
-- Execute este arquivo após o schema.sql

USE cafeteria_db;

-- Inserir categorias (idempotente)
INSERT IGNORE INTO categoria (categoria_id, nome, descricao) VALUES
(1, 'Cafés', 'Diversos tipos de cafés especiais'),
(2, 'Bebidas Quentes', 'Bebidas quentes variadas'),
(3, 'Bebidas Frias', 'Bebidas geladas e refrescantes'),
(4, 'Doces', 'Sobremesas e doces artesanais'),
(5, 'Salgados', 'Lanches e salgados'),
(6, 'Grãos', 'Grãos de café para preparo em casa');

-- Inserir produtos (idempotente)
INSERT IGNORE INTO produto (produto_id, categoria_id, nome, descricao, sku, preco, ativo) VALUES
-- Cafés
(1, 1, 'Espresso Tradicional', 'Café espresso tradicional italiano', 'CAF001', 4.50, TRUE),
(2, 1, 'Café Americano', 'Espresso diluído em água quente', 'CAF002', 5.00, TRUE),
(3, 1, 'Café com Leite', 'Café tradicional com leite vaporizado', 'CAF003', 6.00, TRUE),

-- Bebidas Quentes
(4, 2, 'Cappuccino', 'Espresso com leite vaporizado e espuma', 'BEB001', 7.50, TRUE),
(5, 2, 'Latte', 'Espresso com muito leite vaporizado', 'BEB002', 8.00, TRUE),
(6, 2, 'Mocha', 'Espresso com chocolate e leite vaporizado', 'BEB003', 9.00, TRUE),
(7, 2, 'Chocolate Quente', 'Chocolate quente cremoso', 'BEB004', 7.00, TRUE),

-- Bebidas Frias
(8, 3, 'Iced Coffee', 'Café gelado tradicional', 'BEB005', 6.50, TRUE),
(9, 3, 'Frappé', 'Café batido com gelo e açúcar', 'BEB006', 8.50, TRUE),
(10, 3, 'Cold Brew', 'Café extraído a frio', 'BEB007', 9.50, TRUE),
(11, 3, 'Smoothie de Frutas', 'Vitamina de frutas naturais', 'BEB008', 10.00, TRUE),

-- Doces
(12, 4, 'Croissant de Chocolate', 'Croissant artesanal com chocolate', 'DOC001', 8.00, TRUE),
(13, 4, 'Bolo de Cenoura', 'Fatia de bolo de cenoura com cobertura', 'DOC002', 7.50, TRUE),
(14, 4, 'Cheesecake', 'Fatia de cheesecake tradicional', 'DOC003', 12.00, TRUE),
(15, 4, 'Brownie', 'Brownie de chocolate com nozes', 'DOC004', 6.50, TRUE),
(16, 4, 'Cookie', 'Cookie de chocolate artesanal', 'DOC005', 4.00, TRUE),

-- Salgados
(17, 5, 'Pão de Açúcar', 'Pão francês tradicional', 'SAL001', 2.50, TRUE),
(18, 5, 'Croissant Salgado', 'Croissant com presunto e queijo', 'SAL002', 9.50, TRUE),
(19, 5, 'Sanduíche Natural', 'Sanduíche natural de frango', 'SAL003', 12.50, TRUE),
(20, 5, 'Quiche Lorraine', 'Quiche tradicional francesa', 'SAL004', 11.00, TRUE),

-- Grãos
(21, 6, 'Grãos Arábica 250g', 'Grãos de café arábica premium', 'GRA001', 25.00, TRUE),
(22, 6, 'Grãos Robusta 250g', 'Grãos de café robusta encorpado', 'GRA002', 20.00, TRUE),
(23, 6, 'Blend Especial 500g', 'Blend especial da casa', 'GRA003', 45.00, TRUE);

-- Inserir estoque para todos os produtos
INSERT IGNORE INTO estoque (produto_id, quantidade) VALUES
(1, 100), (2, 100), (3, 100), (4, 80), (5, 80), (6, 70),
(7, 60), (8, 90), (9, 75), (10, 65), (11, 55), (12, 40),
(13, 35), (14, 25), (15, 50), (16, 80), (17, 150), (18, 45),
(19, 30), (20, 35), (21, 20), (22, 25), (23, 15);

-- Inserir alguns cupons de exemplo
INSERT IGNORE INTO cupom (cupom_id, codigo, tipo, valor, valido_de, valido_ate, ativo) VALUES
(1, 'BEMVINDO10', 'PERCENTUAL', 10.00, '2024-01-01', '2025-12-31', TRUE),
(2, 'FRETE5', 'VALOR', 5.00, '2024-01-01', '2025-12-31', TRUE),
(3, 'CAFE20', 'PERCENTUAL', 20.00, '2024-01-01', '2025-06-30', TRUE);

COMMIT;
