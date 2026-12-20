-- 02. 데이터 품질 점검: 분석 전에 키 중복, 조인 범위, 날짜 범위를 확인
USE olist_funnel;

-- (1) 키 중복: 리드와 계약 모두 mql_id가 고유해야 한다
SELECT 'mql 중복 mql_id' AS check_item, COUNT(*) - COUNT(DISTINCT mql_id) AS value FROM mql
UNION ALL SELECT 'closed_deals 중복 mql_id', COUNT(*) - COUNT(DISTINCT mql_id) FROM closed_deals
UNION ALL SELECT 'closed_deals 중복 seller_id', COUNT(*) - COUNT(DISTINCT seller_id) FROM closed_deals
-- (2) 조인 범위: 모든 계약이 리드 테이블에 있어야 퍼널로 이을 수 있다
UNION ALL SELECT '리드에 없는 계약 건수', COUNT(*) FROM closed_deals d LEFT JOIN mql m USING (mql_id) WHERE m.mql_id IS NULL
-- (3) 결측: 계약일과 판매자 ID는 모든 계약에 있어야 한다
UNION ALL SELECT '계약일 결측', SUM(won_date IS NULL) FROM closed_deals
UNION ALL SELECT '판매자 ID 결측', SUM(seller_id IS NULL) FROM closed_deals
UNION ALL SELECT '유입 채널 결측(리드)', SUM(origin IS NULL) FROM mql
UNION ALL SELECT '상품 수 신고값 결측(계약)', SUM(declared_product_catalog_size IS NULL) FROM closed_deals
-- (4) 논리 오류: 계약일이 첫 연락일보다 빠른 건
UNION ALL SELECT '계약일 < 첫 연락일', COUNT(*) FROM closed_deals d JOIN mql m USING (mql_id) WHERE DATE(d.won_date) < m.first_contact_date;

-- (5) 날짜 범위
SELECT 'mql.first_contact_date' AS col, MIN(first_contact_date) AS min_date, MAX(first_contact_date) AS max_date FROM mql
UNION ALL SELECT 'closed_deals.won_date', MIN(won_date), MAX(won_date) FROM closed_deals
UNION ALL SELECT 'orders.order_purchase_timestamp', MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;

-- (6) 계약 판매자 중 주문 데이터에서 판매 기록이 있는 비율, 계약 전에 판매한 이상 건
WITH seller_first_sale AS (
    SELECT oi.seller_id, MIN(o.order_purchase_timestamp) AS first_sale_at
    FROM order_items oi
    JOIN orders o USING (order_id)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oi.seller_id
)
SELECT COUNT(*)                                                   AS deals,
       SUM(s.first_sale_at IS NOT NULL)                           AS deals_with_sale,
       SUM(s.first_sale_at < d.won_date)                          AS sale_before_won,
       ROUND(AVG(s.first_sale_at IS NOT NULL) * 100, 1)           AS pct_with_sale
FROM closed_deals d
LEFT JOIN seller_first_sale s USING (seller_id);

-- (7) 상품 수 신고값이 언제부터 채워졌는가: 계약 월별 입력 비율
--     이 값은 2018-08-14 이후 계약에만 있어, 퍼널 단계를 나누는 기준으로 쓸 수 없다.
SELECT DATE_FORMAT(won_date, '%Y-%m')                          AS won_month,
       COUNT(*)                                                AS deals,
       SUM(declared_product_catalog_size IS NOT NULL)          AS catalog_size_filled
FROM closed_deals
GROUP BY won_month
ORDER BY won_month;
