# FraudLens: Card Transaction Fraud Analytics

An end-to-end analysis of **1.85 million card transactions** that shows where fraud concentrates and turns the patterns into screening rules a review team can act on. Built with **Python, SQL (DuckDB) and Tableau**.

## Results

Sending a payment to review when it trips **two or more** of four rules, checked on 555,719 later transactions:

| Payments reviewed | Fraud cases caught | Fraud value caught | Precision |
| :--: | :--: | :--: | :--: |
| **1.8%** | **70%** | **96%** | 15% |

In plain terms: reviewing fewer than 2 payments in 100 covers almost all of the money at risk. About 85 of every 100 flagged payments are genuine, so a flag should trigger a check rather than a block.

## What the data shows

- **Fraud is rare but expensive:** 9,651 cases, 0.52% of transactions.
- **Late night is the risk window:** payments between 10pm and 4am are far more likely to be fraudulent than daytime ones.
- **Size matters:** from January 2019 to 21 June 2020, about 23% of payments of $500 or more were fraudulent, against under 0.3% of those below $200.
- **Three categories lead:** online shopping, online miscellaneous and in-store grocery have the highest fraud rates.
- **Behaviour changes:** the median fraudulent payment is 5.2 times the card's earlier average; the median genuine one is 0.7 times.

![Fraud rate by hour of day](docs/images/fraud_rate_by_hour.png)

![Share of fraud value caught against review load](docs/images/rule_tradeoff.png)

## Screening rules

| Rule | Condition |
|---|---|
| R1 | Amount of $500 or more |
| R2 | $200 or more between 10pm and 4am |
| R3 | $200 or more in online shopping, online miscellaneous or grocery POS |
| R4 | At least 5x the card's earlier average, and $200 or more |

Thresholds come from January 2019 to 21 June 2020 and are checked on 21 June to 31 December 2020. Card history uses only payments made before the one being scored.

## Dashboard

[`tableau/FraudLens.twbx`](tableau/FraudLens.twbx) holds three dashboards:

1. **Overview:** headline figures, loss by category and the monthly fraud rate.
2. **Patterns:** hour by amount heat map, state map, category and age views.
3. **Screening rules:** value caught, review load and precision for each rule, the merchants with the highest losses and the recommendation.

## How it works

```mermaid
flowchart LR
    A[Raw CSVs] --> B[SQL cleaning<br/>and anonymising]
    B --> C[Card behaviour<br/>features]
    C --> D[Rule evaluation]
    C --> E[Analysis notebook]
    D --> F[Hyper extract]
    F --> G[Tableau dashboards]
```

| Path | Contents |
|---|---|
| [`sql/`](sql) | Cleaning, window-function features, rule evaluation, dashboard tables |
| [`src/`](src) | Pipeline runner with reconciliation checks, and the Tableau extract export |
| [`notebooks/`](notebooks/fraud_analysis.ipynb) | Analysis, charts and conclusions |
| [`docs/data_dictionary.md`](docs/data_dictionary.md) | Every field and measure |

## Run it

1. Download the [dataset from Kaggle](https://www.kaggle.com/datasets/kartik2112/fraud-detection) (CC0) and put `fraudTrain.csv` and `fraudTest.csv` in `data/raw/`.
2. Run:

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python src/pipeline.py
python src/export_extract.py
jupyter notebook notebooks/fraud_analysis.ipynb
```

## Limits

- The data is **simulated**, so patterns are cleaner than in real card traffic. These results show method, not production performance.
- The first profiling pass covered both periods, so the later-period check is not a fully blind test.
- Missed frauds are mostly small ones; a trained model with explicit costs would be the next step.
- Names, card numbers, street addresses and dates of birth are dropped before analysis.

## Author

**Manas Saxena** · [GitHub](https://github.com/ManasSaxena14) · [LinkedIn](https://www.linkedin.com/in/manas-saxena-1b3b27324) · [Portfolio](https://manas-saxena.vercel.app)
