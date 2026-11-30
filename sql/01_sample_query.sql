-- Stage 1 sample query: delivered orders in scope, one row per order with its latest review.
-- Expected row count: 95,823
SELECT o.order_id, o.order_purchase_timestamp, o.order_estimated_delivery_date, r.review_score
FROM olist.orders o
JOIN (SELECT DISTINCT ON (order_id) order_id, review_score
      FROM olist.order_reviews
      ORDER BY order_id, review_answer_timestamp DESC) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL;
