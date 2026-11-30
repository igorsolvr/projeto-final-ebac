USE projeto;

-- VALIDAÇÃO DA QUALIDADE DOS DADOS

-- 1. Verificar valores nulos em pedidos

SELECT
    COUNT(*) AS total_pedidos,
    SUM(order_id IS NULL) AS order_id_nulo,
    SUM(customer_id IS NULL) AS customer_id_nulo,
    SUM(order_status IS NULL) AS status_nulo,
    SUM(order_purchase_timestamp IS NULL) AS compra_nula,
    SUM(order_approved_at IS NULL) AS aprovacao_nula,
    SUM(order_delivered_customer_date IS NULL) AS entrega_nula
FROM pedidos;


-- 2. Avaliar valores nulos conforme o status do pedido

SELECT
    order_status,
    COUNT(*) AS total_pedidos,
    SUM(order_approved_at IS NULL) AS aprovacao_nula,
    SUM(order_delivered_carrier_date IS NULL)
        AS envio_transportadora_nulo,
    SUM(order_delivered_customer_date IS NULL)
        AS entrega_cliente_nula,
    SUM(order_estimated_delivery_date IS NULL)
        AS previsao_entrega_nula
FROM pedidos
GROUP BY order_status
ORDER BY total_pedidos DESC;


-- 3. Validar os status existentes

SELECT
    order_status,
    COUNT(*) AS total_pedidos
FROM pedidos
GROUP BY order_status
ORDER BY total_pedidos DESC;


-- 4. Validar preços e fretes

SELECT
    SUM(price IS NULL) AS precos_nulos,
    SUM(price <= 0) AS precos_invalidos,
    SUM(freight_value IS NULL) AS fretes_nulos,
    SUM(freight_value < 0) AS fretes_invalidos
FROM itens_pedido;


-- 5. Validar notas das avaliações

SELECT
    review_score,
    COUNT(*) AS quantidade
FROM avaliacoes
GROUP BY review_score
ORDER BY review_score;

SELECT *
FROM avaliacoes
WHERE review_score NOT BETWEEN 1 AND 5
   OR review_score IS NULL;


-- 6. Verificar a coerência das datas

SELECT
    COUNT(*) AS pedidos_inconsistentes
FROM pedidos
WHERE order_approved_at < order_purchase_timestamp;

SELECT
    COUNT(*) AS entregas_inconsistentes
FROM pedidos
WHERE order_delivered_customer_date < order_purchase_timestamp;

SELECT
    COUNT(*) AS envios_apos_entrega
FROM pedidos
WHERE order_delivered_carrier_date >
      order_delivered_customer_date;


-- 7. Detalhar os registros com envio após a entrega

SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,

    TIMESTAMPDIFF(
        HOUR,
        order_delivered_customer_date,
        order_delivered_carrier_date
    ) AS horas_envio_apos_entrega

FROM pedidos

WHERE order_delivered_carrier_date >
      order_delivered_customer_date

ORDER BY horas_envio_apos_entrega DESC;
