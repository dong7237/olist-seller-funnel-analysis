-- 07. 첫 연락부터 계약까지 걸린 기간: 채널별 중앙값과 30일 안 계약 비율
-- MySQL 8에는 MEDIAN이 없어 ROW_NUMBER로 중앙값을 구했다.
-- 계약일이 첫 연락일보다 이른 1건(데이터 오류)은 제외했다.
USE olist_funnel;

WITH lt AS (
    SELECT COALESCE(m.origin, '(미기록)') AS origin,
           DATEDIFF(d.won_date, m.first_contact_date) AS days_to_close
    FROM mql m
    JOIN closed_deals d USING (mql_id)
    WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
      AND DATEDIFF(d.won_date, m.first_contact_date) BETWEEN 0 AND 90
),
ranked AS (
    SELECT origin, days_to_close,
           ROW_NUMBER() OVER (PARTITION BY origin ORDER BY days_to_close) AS rn,
           COUNT(*)     OVER (PARTITION BY origin)                         AS n
    FROM lt
)
SELECT origin,
       MAX(n)                                                         AS deals,
       ROUND(AVG(CASE WHEN rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2)) THEN days_to_close END), 1) AS median_days,
       ROUND(AVG(days_to_close), 1)                                   AS mean_days,
       ROUND(AVG(days_to_close <= 30) * 100, 1)                       AS within_30d_pct
FROM ranked
GROUP BY origin
UNION ALL
SELECT '(전체)', COUNT(*),
       (SELECT ROUND(AVG(days_to_close), 1) FROM (
            SELECT days_to_close, ROW_NUMBER() OVER (ORDER BY days_to_close) AS rn, COUNT(*) OVER () AS n FROM lt
        ) t WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2))),
       ROUND(AVG(days_to_close), 1),
       ROUND(AVG(days_to_close <= 30) * 100, 1)
FROM lt
ORDER BY deals DESC;
