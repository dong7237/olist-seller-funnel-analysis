-- 11. 계약한 셀러의 특성: 규모, 계약 후 매출과 주문 수, 60일 안의 첫 판매 여부
-- 유입 채널이 기록된 계약만 사용. 첫 판매는 60일을 모두 볼 수 있는 2018-06-30 이전 계약만 계산
USE olist_funnel;

WITH sale AS (
    SELECT oi.seller_id, oi.order_id, oi.price, o.order_purchase_timestamp AS sold_at
    FROM order_items oi
    JOIN orders o USING (order_id)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
first_sale AS (
    SELECT seller_id, MIN(sold_at) AS first_sale_at
    FROM sale
    GROUP BY seller_id
),
after_deal AS (
    SELECT d.seller_id, SUM(s.price) AS revenue, COUNT(DISTINCT s.order_id) AS orders
    FROM closed_deals d
    JOIN sale s ON s.seller_id = d.seller_id AND s.sold_at >= d.won_date
    GROUP BY d.seller_id
)
SELECT d.seller_id,
       CASE WHEN m.origin IN ('organic_search', 'paid_search') THEN '검색'
            WHEN m.origin = 'direct_traffic' THEN '직접 유입'
            WHEN m.origin = 'referral'       THEN '추천'
            WHEN m.origin = 'social'         THEN '소셜'
            WHEN m.origin = 'email'          THEN '이메일' END                                  AS channel,
       d.lead_type,
       a.revenue,
       a.orders,
       CASE WHEN d.won_date >= '2018-07-01' THEN NULL
            WHEN f.first_sale_at <= DATE_ADD(d.won_date, INTERVAL 60 DAY) THEN 1 ELSE 0 END     AS sold_60d
FROM closed_deals d
JOIN mql m USING (mql_id)
LEFT JOIN after_deal a ON a.seller_id = d.seller_id
LEFT JOIN first_sale f ON f.seller_id = d.seller_id
WHERE m.origin IN ('organic_search', 'paid_search', 'direct_traffic', 'referral', 'social', 'email')
ORDER BY channel, d.seller_id;
