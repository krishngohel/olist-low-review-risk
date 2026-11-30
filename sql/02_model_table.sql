-- One row per delivered order in scope (same population as 01_sample_query.sql).
-- Label: low_review = 1 if the order's latest review_score is 1 or 2.
-- Feature columns only use information available when the carrier picks the order up
-- (purchase, approval, shipping limit, carrier pickup, estimated delivery, items, payment, geography).
-- order_delivered_customer_date is used ONLY in the WHERE clause to define the population; it is never selected.
WITH latest_review AS (
    SELECT DISTINCT ON (order_id) order_id, review_score
    FROM olist.order_reviews
    ORDER BY order_id, review_answer_timestamp DESC
),
items AS (
    SELECT oi.order_id,
           COUNT(*)                                             AS n_items,
           COUNT(DISTINCT oi.seller_id)                         AS n_sellers,
           SUM(oi.price)                                        AS price_total,
           SUM(oi.freight_value)                                AS freight_total,
           MAX(oi.shipping_limit_date)                          AS shipping_limit_date,
           SUM(p.product_weight_g)                              AS weight_g,
           SUM(p.product_length_cm * p.product_height_cm * p.product_width_cm) AS volume_cm3,
           (ARRAY_AGG(oi.seller_id ORDER BY oi.order_item_id))[1]  AS seller_id,
           (ARRAY_AGG(COALESCE(t.product_category_name_english, p.product_category_name)
                      ORDER BY oi.order_item_id))[1]            AS category
    FROM olist.order_items oi
    LEFT JOIN olist.products p ON p.product_id = oi.product_id
    LEFT JOIN olist.product_category_name_translation t
           ON t.product_category_name = p.product_category_name
    GROUP BY oi.order_id
),
pay AS (
    SELECT order_id,
           (ARRAY_AGG(payment_type ORDER BY payment_sequential))[1] AS payment_type,
           MAX(payment_installments)                                AS installments
    FROM olist.order_payments
    GROUP BY order_id
)
SELECT o.order_id,
       o.order_purchase_timestamp,
       o.order_approved_at,
       i.shipping_limit_date,
       o.order_delivered_carrier_date,
       o.order_estimated_delivery_date,
       i.n_items, i.n_sellers, i.price_total, i.freight_total, i.weight_g, i.volume_cm3, i.category,
       pay.payment_type, pay.installments,
       c.customer_state, s.seller_state,
       (r.review_score <= 2)::int AS low_review
FROM olist.orders o
JOIN latest_review r        ON r.order_id = o.order_id
LEFT JOIN items i           ON i.order_id = o.order_id
LEFT JOIN pay               ON pay.order_id = o.order_id
LEFT JOIN olist.customers c ON c.customer_id = o.customer_id
LEFT JOIN olist.sellers s   ON s.seller_id = i.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
ORDER BY o.order_purchase_timestamp, o.order_id;
