-- 04. 유입 채널별 리드 규모와 90일 계약 전환율 (2018-01 ~ 2018-05 리드)
USE olist_funnel;

SELECT COALESCE(m.origin, '(미기록)')                                    AS origin,
       COUNT(*)                                                           AS mql,
       ROUND(COUNT(*) / SUM(COUNT(*)) OVER () * 100, 1)                   AS mql_share_pct,
       SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90) AS won_90d,
       ROUND(SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90)
             / COUNT(*) * 100, 2)                                         AS won_rate_pct
FROM mql m
LEFT JOIN closed_deals d USING (mql_id)
WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
GROUP BY COALESCE(m.origin, '(미기록)')
ORDER BY mql DESC;
