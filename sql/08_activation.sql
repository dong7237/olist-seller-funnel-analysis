-- 08. 계약 후 60일 안에 첫 판매가 일어났는가: 판매자 유형별
-- 대상: 계약일이 2018-06-30 이전인 계약 (주문 데이터가 2018-08 말에 끊겨 60일 관찰이 가능한 계약)
USE olist_funnel;

WITH seller_first_sale AS (
    SELECT oi.seller_id, MIN(o.order_purchase_timestamp) AS first_sale_at
    FROM order_items oi
    JOIN orders o USING (order_id)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oi.seller_id
),
deal AS (
    SELECT d.*,
           CASE WHEN s.first_sale_at <= DATE_ADD(d.won_date, INTERVAL 60 DAY) THEN 1 ELSE 0 END AS sold_60d
    FROM closed_deals d
    LEFT JOIN seller_first_sale s USING (seller_id)
    WHERE d.won_date < '2018-07-01'
)
SELECT '(전체)' AS dimension, '(전체)' AS value,
       COUNT(*) AS deals, SUM(sold_60d) AS sold_60d, ROUND(AVG(sold_60d) * 100, 1) AS activation_pct
FROM deal
UNION ALL
SELECT 'lead_type', COALESCE(lead_type, '(미기록)') AS value,
       COUNT(*), SUM(sold_60d), ROUND(AVG(sold_60d) * 100, 1)
FROM deal GROUP BY COALESCE(lead_type, '(미기록)')
UNION ALL
SELECT 'business_type', COALESCE(business_type, '(미기록)'),
       COUNT(*), SUM(sold_60d), ROUND(AVG(sold_60d) * 100, 1)
FROM deal GROUP BY COALESCE(business_type, '(미기록)')
UNION ALL
SELECT 'business_segment', business_segment,
       COUNT(*), SUM(sold_60d), ROUND(AVG(sold_60d) * 100, 1)
FROM deal GROUP BY business_segment HAVING COUNT(*) >= 20
ORDER BY dimension, deals DESC;
