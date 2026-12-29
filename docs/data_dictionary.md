# Data dictionary

## transactions / features (one row per payment)

| Field | Meaning |
|---|---|
| txn_id | Transaction identifier |
| card_id | Anonymised card number |
| txn_time, txn_hour, txn_month | When the payment happened |
| sample | `design` (to 21 June 2020) or `holdout` (after it) |
| merchant, category | Where the money went |
| amount | Payment value in US dollars |
| gender, age, age_band | Cardholder profile |
| state, city_pop | Cardholder location |
| is_fraud | 1 if the payment is labelled fraudulent |
| txns_prior_24h | Payments on the same card in the previous 24 hours |
| card_avg_before | Card's average payment before this one |
| amount_vs_card_avg | amount / card_avg_before |
| amount_band, day_part | Groupings used by the dashboard |

## Measures

| Measure | Definition |
|---|---|
| Fraud rate | Fraud cases / transactions |
| Fraud share of value | Fraud value / total value |
| Share of transactions reviewed | Flagged / transactions |
| Precision | Fraudulent flagged payments / flagged payments |
| Fraud cases caught (recall) | Fraudulent flagged payments / all fraud cases |
| Fraud value caught | Value of fraud flagged / all fraud value |
