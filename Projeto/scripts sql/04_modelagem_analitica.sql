-- MODELAGEM DA BASE ANALITICA

-- 1. Consolidar possíveis avaliacoes multiplas por pedido

CREATE OR REPLACE VIEW vw_avaliacao_pedido AS
SELECT
    order_id,
    ROUND(AVG(review_score), 2) AS review_score,
    COUNT(*) AS quantidade_avaliacoes
FROM avaliacoes
GROUP BY order_id;


-- 2. Criar a view analitica de vendas por item

CREATE OR REPLACE VIEW vw_vendas_analitica AS
SELECT
    -- Dados do pedido
    p.order_id,
    p.customer_id,
    p.order_status,
    p.order_purchase_timestamp,
    p.order_approved_at,
    p.order_delivered_carrier_date,
    p.order_delivered_customer_date,
    p.order_estimated_delivery_date,

    -- Dados do item
    ip.order_item_id,
    ip.product_id,
    ip.seller_id,
    ip.shipping_limit_date,
    ip.price,
    ip.freight_value,

    -- Dados do produto e da categoria
    pr.product_category_name,

    COALESCE(
        c.product_category_name_english,
        pr.product_category_name,
        'sem_categoria'
    ) AS categoria,

    -- Avaliacao consolidada do pedido
    a.review_score,
    a.quantidade_avaliacoes

FROM pedidos p

INNER JOIN itens_pedido ip
    ON p.order_id = ip.order_id

LEFT JOIN produtos pr
    ON ip.product_id = pr.product_id

LEFT JOIN categorias c
    ON pr.product_category_name = c.product_category_name

LEFT JOIN vw_avaliacao_pedido a
    ON p.order_id = a.order_id;


-- 3. Validacoes da Modelagem 

-- 3.1 Visualizar uma amostra

SELECT *
FROM vw_vendas_analitica
LIMIT 10;


-- 3.2 Comparar a quantidade de itens

SELECT
    (SELECT COUNT(*) FROM itens_pedido)
        AS itens_tabela_original,

    (SELECT COUNT(*) FROM vw_vendas_analitica)
        AS itens_view;


-- 3.3 Verificar duplicidade na chave lógica da view

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS quantidade
FROM vw_vendas_analitica
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1;


-- 3.4 Verificar cobertura das avaliações

SELECT
    COUNT(*) AS total_itens,
    SUM(review_score IS NULL) AS itens_sem_avaliacao,
    SUM(review_score IS NOT NULL) AS itens_com_avaliacao
FROM vw_vendas_analitica;


-- 3.5 Validar a tabela original de avaliações

SELECT
    COUNT(*) AS total_avaliacoes,
    COUNT(DISTINCT review_id) AS reviews_distintos,
    COUNT(DISTINCT order_id) AS pedidos_avaliados,
    SUM(order_id IS NULL) AS order_id_nulo,
    SUM(review_score IS NULL) AS nota_nula
FROM avaliacoes;
