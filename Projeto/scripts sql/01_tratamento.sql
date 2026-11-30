-- Criar database

CREATE DATABASE IF NOT EXISTS projeto;
USE projeto;

-- 1. Compreensão da base de dados

DESCRIBE pedidos;
DESCRIBE itens_pedido;
DESCRIBE produtos;
DESCRIBE categorias;
DESCRIBE avaliacoes;

SELECT * FROM pedidos LIMIT 5;
SELECT * FROM produtos LIMIT 5;
SELECT * FROM itens_pedido LIMIT 5;
SELECT * FROM categorias LIMIT 5;
SELECT * FROM avaliacoes LIMIT 5;

SELECT COUNT(*) FROM pedidos;
SELECT COUNT(*) FROM produtos;
SELECT COUNT(*) FROM itens_pedido;
SELECT COUNT(*) FROM categorias;
SELECT COUNT(*) FROM avaliacoes;


-- 2. Tratamento da tabela pedidos

-- 2.1 Verificar datas inválidas
SELECT * 
FROM pedidos
WHERE order_purchase_timestamp IS NOT NULL
AND STR_TO_DATE(
	order_purchase_timestamp,
    '%Y-%m-%d %H:%i:%s'
) IS NULL;

-- 2.2 Verificar amostra da coluna de data
SELECT order_purchase_timestamp
FROM pedidos
LIMIT 10;

-- 2.3 Alterar colunas textuais
ALTER TABLE pedidos
MODIFY order_id VARCHAR(50),
MODIFY customer_id VARCHAR(50),
MODIFY order_status VARCHAR(50);

-- Durante a conversão para DATETIME, foram identificadas strings vazias. Esses valores foram convertidos para NULL.

-- 2.4 Transformar strings vazias em NULL
SET SQL_SAFE_UPDATES = 0;

UPDATE pedidos
SET
    order_approved_at = NULLIF(order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(order_delivered_customer_date, ''),
    order_estimated_delivery_date = NULLIF(order_estimated_delivery_date, '');

DESCRIBE pedidos;

-- 2.5 Alterar colunas de data
ALTER TABLE pedidos
MODIFY order_purchase_timestamp DATETIME,
MODIFY order_approved_at DATETIME,
MODIFY order_delivered_carrier_date DATETIME,
MODIFY order_delivered_customer_date DATETIME,
MODIFY order_estimated_delivery_date DATETIME;

SET SQL_SAFE_UPDATES = 1;

-- 2.6 Validar alteração dos tipos
DESCRIBE pedidos;

-- 2.7 Verificar unicidade dos valores de order_id
SELECT
	COUNT(*) AS total_registros,
    COUNT(DISTINCT order_id) AS pedidos_unicos
FROM pedidos;
-- Caso o total de registros seja igual ao total de valores distintos,
-- a coluna pode ser utilizada como chave primária.

SELECT order_id, COUNT(*) AS qtd
FROM pedidos
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 2.8 Criar chave primária
ALTER TABLE pedidos
ADD PRIMARY KEY (order_id);


-- 3. Tratamento tabela categorias
ALTER TABLE categorias
CHANGE COLUMN `ï»¿product_category_name`
product_category_name VARCHAR(100);

ALTER TABLE categorias
MODIFY product_category_name VARCHAR(100),
MODIFY product_category_name_english VARCHAR(100);

-- 3.1 Criar chave primária
ALTER TABLE categorias
ADD PRIMARY KEY (product_category_name);


-- 4 Tratamento tabela itens_pedido
ALTER TABLE itens_pedido
MODIFY shipping_limit_date DATETIME;

ALTER TABLE itens_pedido
MODIFY order_id VARCHAR(50),
MODIFY order_item_id INT,
MODIFY product_id VARCHAR(50),
MODIFY seller_id VARCHAR(50);

-- 4.1 Ajustar campos monetários
ALTER TABLE itens_pedido
MODIFY price DECIMAL(10,2),
MODIFY freight_value DECIMAL(10,2);

-- 4.2 Verificar unicidade
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id)) AS itens_unicos
FROM itens_pedido;
-- Caso o total de registros seja igual ao total de combinações distintas,
-- os campos podem ser utilizados como chave primária composta.

-- 4.3 Criar chave primária
ALTER TABLE itens_pedido
ADD PRIMARY KEY (order_id, order_item_id);

-- 5. Tratamento tabela produtos
ALTER TABLE produtos
MODIFY product_id VARCHAR(50);

-- 5.1 Verificar unicidade
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT product_id) AS produtos_unicos
FROM produtos;
-- Caso o total de registros seja igual ao total de valores distintos,
-- a coluna pode ser utilizada como chave primária.

-- 5.2 Criar chave primária
ALTER TABLE produtos
ADD PRIMARY KEY (product_id);


DESCRIBE pedidos;
DESCRIBE itens_pedido;
DESCRIBE produtos;
DESCRIBE categorias;
DESCRIBE avaliacoes;




