-- Olist seller retention: queries behind the headline figures (MySQL 8)
-- Run these after loading the data into the tables in schema.sql.
USE olist_ecommerce;

-- 1. Overall retention: share of Q1 2018 sellers who sold again in Q2 2018
SELECT COUNT(*)                                AS q1_sellers,
       SUM(sold_in_q2_2018)                    AS retained,
       ROUND(100 * AVG(sold_in_q2_2018), 2)    AS retention_pct
FROM seller_retention_summary;

-- 2. The same figure worked out from the order tables, as a check on the
--    summary table. A seller is active in a quarter if they have at least one
--    delivered order placed in it.
WITH activity AS (
    SELECT oi.seller_id,
           MAX(o.order_purchase_timestamp >= '2018-01-01'
               AND o.order_purchase_timestamp < '2018-04-01') AS active_q1,
           MAX(o.order_purchase_timestamp >= '2018-04-01'
               AND o.order_purchase_timestamp < '2018-07-01') AS active_q2
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)
SELECT COUNT(*)                          AS q1_sellers,
       SUM(active_q2)                    AS retained,
       ROUND(100 * AVG(active_q2), 2)    AS retention_pct
FROM activity
WHERE active_q1 = 1;

-- 3. Retention by Q1 sales value (product price, freight excluded)
SELECT IF(q1_2018_sales_value_brl > 1000, 'Above R$1,000', 'R$1,000 or less') AS q1_sales,
       COUNT(*)                                AS sellers,
       ROUND(100 * AVG(sold_in_q2_2018), 1)    AS retention_pct
FROM seller_retention_summary
GROUP BY q1_sales
ORDER BY retention_pct DESC;

-- 4. Retention by region
SELECT r.region_name,
       COUNT(*)                                AS sellers,
       ROUND(100 * AVG(s.sold_in_q2_2018), 1)  AS retention_pct
FROM seller_retention_summary s
JOIN sellers se      ON se.seller_id = s.seller_id
JOIN region_state r  ON r.state_code = se.seller_state
GROUP BY r.region_name
ORDER BY sellers DESC;