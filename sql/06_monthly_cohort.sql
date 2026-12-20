-- 06. 첫 연락 월별 코호트: 30일, 60일, 90일 안에 계약한 비율
USE olist_funnel;

SELECT DATE_FORMAT(m.first_contact_date, '%Y-%m')                               AS cohort,
       COUNT(*)                                                                  AS mql,
       ROUND(SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 30) / COUNT(*) * 100, 2) AS won_30d_pct,
       ROUND(SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 60) / COUNT(*) * 100, 2) AS won_60d_pct,
       ROUND(SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90) / COUNT(*) * 100, 2) AS won_90d_pct
FROM mql m
LEFT JOIN closed_deals d USING (mql_id)
WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
GROUP BY cohort
ORDER BY cohort;
