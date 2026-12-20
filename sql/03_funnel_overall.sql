-- 03. 전체 퍼널: 리드 -> 계약(90일 이내) -> 첫 판매(계약 후 60일 이내)
-- 분석 대상: 2018-01-01 ~ 2018-05-31 첫 연락 리드
--   * 계약 기록이 2017-12-05부터만 있어 2017년 리드의 전환은 과소 집계된다.
--   * 마지막 리드(2018-05-31)도 90일 관찰 기간이 계약 데이터 종료일(2018-11-14) 안에 들어온다.
-- 첫 판매: 계약일이 2018-06-30 이전인 계약만 대상으로 한다. 주문 데이터가 2018-08 말에 끊기므로 60일을 모두 관찰할 수 있는 계약으로 제한했다.
USE olist_funnel;

WITH seller_first_sale AS (
    SELECT oi.seller_id, MIN(o.order_purchase_timestamp) AS first_sale_at
    FROM order_items oi
    JOIN orders o USING (order_id)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oi.seller_id
),
leads AS (
    SELECT m.mql_id,
           d.won_date,
           CASE WHEN d.mql_id IS NOT NULL
                 AND DATEDIFF(d.won_date, m.first_contact_date) <= 90 THEN 1 ELSE 0 END AS won_90d,
           CASE WHEN d.won_date < '2018-07-01' THEN 1 ELSE 0 END                   AS activation_eligible,
           CASE WHEN s.first_sale_at IS NOT NULL
                 AND s.first_sale_at <= DATE_ADD(d.won_date, INTERVAL 60 DAY) THEN 1 ELSE 0 END AS sold_60d
    FROM mql m
    LEFT JOIN closed_deals d USING (mql_id)
    LEFT JOIN seller_first_sale s ON s.seller_id = d.seller_id
    WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
)
SELECT COUNT(*)                                                         AS mql,
       SUM(won_90d)                                                     AS won_90d,
       ROUND(SUM(won_90d) / COUNT(*) * 100, 2)                          AS won_rate_pct,
       SUM(won_90d * activation_eligible)                               AS won_eligible_for_activation,
       SUM(won_90d * activation_eligible * sold_60d)                    AS first_sale_60d,
       ROUND(SUM(won_90d * activation_eligible * sold_60d)
             / NULLIF(SUM(won_90d * activation_eligible), 0) * 100, 2)  AS activation_rate_pct
FROM leads;
