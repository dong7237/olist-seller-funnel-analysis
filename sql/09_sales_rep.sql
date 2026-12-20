-- 09. 영업 담당자(SR)별 성과
-- 주의: 계약 데이터에는 성사된 건만 있어 담당자별 "성사율"은 계산할 수 없다.
--       대신 같은 기준(2018-01 ~ 05 리드, 90일 이내 계약)으로 계약 수, 계약까지 걸린 기간, 계약 후 60일 첫 판매율을 비교했다.
--       첫 판매율은 판매 기록이 없는 판매자를 0으로 넣어 계산한다(NULL이 평균에서 빠지면 부풀려진다).
USE olist_funnel;

WITH seller_first_sale AS (
    SELECT oi.seller_id, MIN(o.order_purchase_timestamp) AS first_sale_at
    FROM order_items oi
    JOIN orders o USING (order_id)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oi.seller_id
),
deal AS (
    SELECT d.sr_id,
           GREATEST(DATEDIFF(d.won_date, m.first_contact_date), 0)                          AS days_to_close,
           d.won_date < '2018-07-01'                                                         AS eligible,
           COALESCE(s.first_sale_at <= DATE_ADD(d.won_date, INTERVAL 60 DAY), 0)             AS sold_60d
    FROM closed_deals d
    JOIN mql m USING (mql_id)
    LEFT JOIN seller_first_sale s USING (seller_id)
    WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
      AND DATEDIFF(d.won_date, m.first_contact_date) <= 90
)
SELECT sr_id,
       COUNT(*)                                             AS deals,
       ROUND(AVG(days_to_close), 1)                         AS mean_days_to_close,
       ROUND(AVG(days_to_close <= 14) * 100, 1)             AS within_14d_pct,
       SUM(eligible)                                        AS activation_eligible,
       SUM(eligible * sold_60d)                             AS sold_60d,
       ROUND(SUM(eligible * sold_60d) / NULLIF(SUM(eligible), 0) * 100, 1) AS activation_pct
FROM deal
GROUP BY sr_id
HAVING COUNT(*) >= 20
ORDER BY deals DESC;
