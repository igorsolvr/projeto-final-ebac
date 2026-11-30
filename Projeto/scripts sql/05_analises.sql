USE projeto;

-- ANALISES DE NEGOCIO
-- 1. INDICADORES GERAIS DOS PEDIDOS

SELECT
    COUNT(*) AS total_pedidos,

    SUM(
        CASE
            WHEN order_status = 'canceled' THEN 1
            ELSE 0
        END
    ) AS pedidos_cancelados,

    SUM(
        CASE
            WHEN order_status = 'unavailable' THEN 1
            ELSE 0
        END
    ) AS pedidos_indisponiveis,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN order_delivered_customer_date >
                     order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) /
        SUM(
            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                 AND order_estimated_delivery_date IS NOT NULL
                THEN 1
                ELSE 0
            END
        ),
        2
    ) AS taxa_atraso_percentual,

    ROUND(
        AVG(
            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                THEN TIMESTAMPDIFF(
                    DAY,
                    order_purchase_timestamp,
                    order_delivered_customer_date
                )
            END
        ),
        1
    ) AS tempo_medio_entrega_dias

FROM pedidos
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01';


-- 2. INDICADORES GERAIS DAS VENDAS

SELECT
    COUNT(*) AS itens_vendidos,
    COUNT(DISTINCT product_id) AS produtos_vendidos,
    ROUND(SUM(price), 2) AS valor_total_produtos
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01';



-- 3. NOTA MEDIA DOS PEDIDOS

SELECT
    COUNT(*) AS pedidos_avaliados,
    ROUND(AVG(a.review_score), 2) AS nota_media
FROM pedidos p
INNER JOIN vw_avaliacao_pedido a
    ON p.order_id = a.order_id
WHERE p.order_purchase_timestamp >= '2017-01-01'
  AND p.order_purchase_timestamp < '2018-09-01'
  AND a.review_score IS NOT NULL;


-- 4. QUANTIDADE DE PEDIDOS POR STATUS

SELECT
    order_status AS status_pedido,
    COUNT(*) AS quantidade_pedidos
FROM pedidos
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY order_status
ORDER BY quantidade_pedidos DESC;


-- 5. CANCELAMENTOS E INDISPONIBILIDADE POR MES

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS ano_mes,

    SUM(
        CASE
            WHEN order_status = 'canceled' THEN 1
            ELSE 0
        END
    ) AS pedidos_cancelados,

    SUM(
        CASE
            WHEN order_status = 'unavailable' THEN 1
            ELSE 0
        END
    ) AS pedidos_indisponiveis

FROM pedidos
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY ano_mes;


-- 6. EVOLUCAO MENSAL DA DEMANDA

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS ano_mes,
    COUNT(DISTINCT order_id) AS pedidos_entregues,
    COUNT(*) AS itens_vendidos,
    ROUND(SUM(price), 2) AS valor_produtos
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY ano_mes;


-- 7. CATEGORIAS MAIS VENDIDAS

SELECT
    COALESCE(product_category_name, 'sem_categoria') AS categoria,
    COUNT(*) AS quantidade_vendida,
    ROUND(SUM(price), 2) AS valor_produtos
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY COALESCE(product_category_name, 'sem_categoria')
ORDER BY quantidade_vendida DESC
LIMIT 10;


-- 8. PRODUTOS MAIS VENDIDOS

SELECT
    product_id,
    COALESCE(product_category_name, 'sem_categoria') AS categoria,
    COUNT(*) AS quantidade_vendida,
    ROUND(SUM(price), 2) AS valor_total_produtos,
    ROUND(AVG(price), 2) AS preco_medio
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY
    product_id,
    COALESCE(product_category_name, 'sem_categoria')
ORDER BY quantidade_vendida DESC
LIMIT 10;


-- 9. GIRO DOS PRODUTOS

SELECT
    product_id,
    COALESCE(product_category_name, 'sem_categoria') AS categoria,

    CASE
        WHEN COUNT(*) = 1 THEN '1 item'
        WHEN COUNT(*) = 2 THEN '2 itens'
        WHEN COUNT(*) BETWEEN 3 AND 5 THEN '3 a 5 itens'
        WHEN COUNT(*) BETWEEN 6 AND 10 THEN '6 a 10 itens'
        ELSE 'Mais de 10 itens'
    END AS faixa_giro,

    COUNT(*) AS quantidade_vendida,
    ROUND(SUM(price), 2) AS valor_total_produtos,
    ROUND(AVG(price), 2) AS preco_medio

FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
  AND product_id IS NOT NULL
GROUP BY
    product_id,
    COALESCE(product_category_name, 'sem_categoria')
ORDER BY quantidade_vendida DESC;


-- 10. ATRASO NA ENTREGA E AVALIACAO DO CLIENTE

SELECT
    CASE
        WHEN p.order_delivered_customer_date >
             p.order_estimated_delivery_date
        THEN 'Atrasado'
        ELSE 'No prazo'
    END AS situacao_entrega,

    COUNT(*) AS total_pedidos,
    ROUND(AVG(a.review_score), 2) AS nota_media

FROM pedidos p
INNER JOIN vw_avaliacao_pedido a
    ON p.order_id = a.order_id
WHERE p.order_purchase_timestamp >= '2017-01-01'
  AND p.order_purchase_timestamp < '2018-09-01'
  AND p.order_delivered_customer_date IS NOT NULL
  AND p.order_estimated_delivery_date IS NOT NULL
  AND a.review_score IS NOT NULL
GROUP BY situacao_entrega
ORDER BY total_pedidos DESC;