# 데이터

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)와
[Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist)를 사용했습니다. 두 데이터 모두 Olist가 Kaggle에 CC BY-NC-SA 4.0으로 공개했습니다.

| 파일 | 출처 | 저장소 포함 | 용도 |
|---|---|---|---|
| `raw/olist_marketing_qualified_leads_dataset.csv` | Marketing Funnel | 포함 | 리드 8,000건 (첫 연락일, 랜딩 페이지, 유입 채널) |
| `raw/olist_closed_deals_dataset.csv` | Marketing Funnel | 포함 | 계약이 성사된 리드 842건 |
| `raw/olist_orders_dataset.csv` | Brazilian E-Commerce | 미포함 (17MB) | 주문 시각 |
| `raw/olist_order_items_dataset.csv` | Brazilian E-Commerce | 미포함 (15MB) | 주문별 셀러와 상품 금액. 계약한 셀러의 첫 판매 시점과 매출 계산 |

미포함 파일은 Kaggle에서 받아 `data/raw/`에 그대로 넣으면 됩니다.
