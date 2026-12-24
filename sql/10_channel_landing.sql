-- 10. 유입 채널과 랜딩 페이지별 90일 계약 전환율 (2018-01 ~ 2018-05 문의)
USE olist_funnel;

-- 10-1. 채널을 다섯 개로 묶어 비교 (유입 경로가 기록되지 않은 문의와 문의가 적은 채널은 제외)
SELECT CASE WHEN m.origin IN ('organic_search', 'paid_search') THEN '검색'
            WHEN m.origin = 'direct_traffic' THEN '직접 유입'
            WHEN m.origin = 'referral'       THEN '추천'
            WHEN m.origin = 'social'         THEN '소셜'
            WHEN m.origin = 'email'          THEN '이메일' END                             AS channel,
       COUNT(*)                                                                          AS leads,
       SUM(CASE WHEN DATEDIFF(d.won_date, m.first_contact_date) <= 90 THEN 1 ELSE 0 END) AS deals
FROM mql m
LEFT JOIN closed_deals d USING (mql_id)
WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
  AND m.origin IN ('organic_search', 'paid_search', 'direct_traffic', 'referral', 'social', 'email')
GROUP BY channel
ORDER BY leads DESC;

-- 10-2. 검색과 소셜을 나눠, 각 채널 안에서 랜딩 페이지별로 비교
SELECT CASE WHEN m.origin = 'social' THEN '소셜' ELSE '검색' END                           AS channel,
       m.landing_page_id,
       COUNT(*)                                                                          AS leads,
       SUM(CASE WHEN DATEDIFF(d.won_date, m.first_contact_date) <= 90 THEN 1 ELSE 0 END) AS deals
FROM mql m
LEFT JOIN closed_deals d USING (mql_id)
WHERE m.first_contact_date BETWEEN '2018-01-01' AND '2018-05-31'
  AND m.origin IN ('organic_search', 'paid_search', 'social')
GROUP BY channel, m.landing_page_id
ORDER BY channel, leads DESC, m.landing_page_id;
