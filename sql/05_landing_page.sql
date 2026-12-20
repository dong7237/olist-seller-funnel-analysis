-- 05. 랜딩 페이지별 전환율: 리드가 30건 이상 모인 페이지만 비교 (2018-01 ~ 2018-05 리드)
USE olist_funnel;

WITH page AS (
    SELECT m.landing_page_id,
           COUNT(*) AS mql,
           SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90) AS won_90d
    FROM mql m
    LEFT JOIN closed_deals d USING (mql_id)
    WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
    GROUP BY m.landing_page_id
)
SELECT landing_page_id,
       mql,
       won_90d,
       ROUND(won_90d / mql * 100, 2)                              AS won_rate_pct,
       ROUND(SUM(mql) OVER (ORDER BY mql DESC, landing_page_id)
             / SUM(mql) OVER () * 100, 1)                         AS cum_mql_share_pct
FROM page
WHERE mql >= 30
ORDER BY mql DESC;

-- 05-2. 같은 채널 안에서 페이지 비교: 오가닉 검색 리드가 50건 이상인 페이지
--       전환율이 낮은 페이지는 대부분 소셜 유입이라, 채널 효과를 빼고 페이지 효과만 보려는 비교다.
SELECT m.landing_page_id,
       COUNT(*)                                                                         AS organic_mql,
       SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90)   AS won_90d,
       ROUND(SUM(d.mql_id IS NOT NULL AND DATEDIFF(d.won_date, m.first_contact_date) <= 90)
             / COUNT(*) * 100, 2)                                                       AS won_rate_pct
FROM mql m
LEFT JOIN closed_deals d USING (mql_id)
WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
  AND m.origin = 'organic_search'
GROUP BY m.landing_page_id
HAVING COUNT(*) >= 50
ORDER BY organic_mql DESC;
