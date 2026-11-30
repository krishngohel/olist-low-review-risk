-- Past 1 and 2 star review comments (Portuguese free text) for delivered orders in scope.
-- Used only as text input for the AI summarization step (ai/prompts/).
SELECT r.order_id, r.review_score, r.review_comment_message
FROM (SELECT DISTINCT ON (order_id) order_id, review_score, review_comment_message
      FROM olist.order_reviews
      ORDER BY order_id, review_answer_timestamp DESC) r
JOIN olist.orders o ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND r.review_score <= 2
  AND r.review_comment_message IS NOT NULL
ORDER BY r.order_id;
