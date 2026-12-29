<div align="center">

# FraudLens

### Card Transaction Fraud Analytics

**Where does card fraud concentrate, and how much of it can four plain rules catch?**

[![Live dashboard](https://img.shields.io/badge/Live_dashboard-Tableau_Public-C2412F?style=for-the-badge)](https://public.tableau.com/views/FraudLens/Overview)

![SQL](https://img.shields.io/badge/SQL-DuckDB-33506B)
![Python](https://img.shields.io/badge/Python-ETL_and_EDA-33506B)
![Tableau](https://img.shields.io/badge/Tableau-5_dashboards-33506B)
![Data](https://img.shields.io/badge/Data-1.85M_simulated_payments-6B7280)

[Results](#results) · [Dashboard](#dashboard) · [Insights](#key-insights) · [Rules](#screening-rules) · [Method](#method) · [Run it](#run-it) · [Limitations](#limitations)

[![FraudLens overview dashboard](docs/images/dashboard_1_overview.png)](https://public.tableau.com/views/FraudLens/Overview)

</div>

## The problem

Only **0.52%** of these card payments are fraudulent, but they add up to **$5.12M**. A review team cannot check every payment, so the question is which few to check.

## Results

Review a payment when it trips **two or more** of the four rules. Checked on 555,719 payments made after the period used to set the rules:

| Payments reviewed | Fraud cases caught | Fraud value caught | Precision |
| :--: | :--: | :--: | :--: |
| **1.8%** | **70%** | **96%** | **15%** |

- About **53 payments a day** go to review.
- Those reviews cover about **$1.08M of $1.13M** in fraud value.
- About 85 of every 100 flagged payments are genuine, so a flag should start a check, not block the card.

## Dashboard

Five pages with sidebar navigation and click-to-filter. **[Open it on Tableau Public](https://public.tableau.com/views/FraudLens/Overview)** or download [`FraudLens.twbx`](tableau/FraudLens.twbx).

| Page | Question it answers |
|---|---|
| Overview | How big is the problem, and where is the money lost? |
| When and where | Which hours, payment sizes and states carry the risk? |
| Customer behaviour | How does a fraudulent payment differ from a card's usual spending? |
| Merchants | Is the loss concentrated in a few merchants? |
| Screening rules | Which rules should a review team run? |

### When and where
Payments from 10pm to 4am are 23% of volume but **85% of fraud cases**.

![When and where dashboard](docs/images/dashboard_2_when_and_where.png)

### Customer behaviour
Payments at five or more times the card's earlier average hold **79% of fraud value**.

![Customer behaviour dashboard](docs/images/dashboard_3_customer_behaviour.png)

### Merchants
The 15 highest-loss merchants hold only **15% of fraud value**, so blocking merchants would do little.

![Merchants dashboard](docs/images/dashboard_4_merchants.png)

### Screening rules
Each rule compared on value caught, cases caught, review load and precision.

![Screening rules dashboard](docs/images/dashboard_5_screening_rules.png)

## Key insights

| Insight | Evidence | What to do |
|---|---|---|
| Late night is the risk window | 85% of fraud cases fall between 10pm and 4am | Apply tighter checks to larger night payments |
| Large payments carry the money | 1.2% of payments are $500 or more, holding 83% of fraud value | Review by value, not only by count |
| Fraud breaks the card's habit | Median fraudulent payment is 5.2 times the card's average; genuine is 0.7 | Compare each payment with the card's own history |
| Three categories dominate | Online shopping, online miscellaneous and in-store shopping hold 80% of fraud value | Weight category in screening |

<sub>The median comparison uses January 2019 to 21 June 2020. The other figures cover the full two years.</sub>

## Screening rules

| Rule | Condition | Reviewed | Cases caught | Value caught | Precision |
|---|---|--:|--:|--:|--:|
| R1 | $500 or more | 1.1% | 48% | 83% | 17% |
| R2 | $200 or more, 10pm to 4am | 1.3% | 64% | 84% | 19% |
| R3 | $200 or more in online shopping, online miscellaneous or in-store grocery | 2.0% | 59% | 77% | 11% |
| R4 | $200 or more and at least 5 times the card's earlier average | 1.7% | 54% | 81% | 12% |
| Any one rule | | 3.4% | 74% | 98% | 9% |
| **Any two or more** | **Recommended** | **1.8%** | **70%** | **96%** | **15%** |

Requiring two rules instead of one roughly halves the review load and gives up about 2 points of value caught.

## Method

```mermaid
flowchart LR
    A[Raw CSVs<br/>1.85M rows] --> B[Clean and<br/>anonymise in SQL]
    B --> C[Card behaviour<br/>features]
    C --> D[Rule design<br/>and check]
    C --> E[Analysis<br/>notebook]
    D --> F[Hyper extract]
    F --> G[Tableau<br/>dashboards]
```

1. **Clean.** Names, card numbers, street addresses and dates of birth are dropped before analysis.
2. **Engineer features.** Window functions compute each card's prior 24-hour activity and earlier average spend, using only payments made before the one being scored.
3. **Explore.** Fraud rate and value by time, amount, category, age and location.
4. **Design and check rules.** Thresholds come from January 2019 to 21 June 2020 and are checked on 21 June to 31 December 2020.
5. **Reconcile.** The pipeline stops if transaction IDs repeat or the dashboard totals differ from the source.
6. **Present.** Aggregates are exported to a Hyper extract for Tableau.

**Skills shown:** SQL window functions, data cleaning, ETL, exploratory data analysis, feature engineering, rule evaluation (precision and recall), dashboard design and data storytelling.

## Repository

| Path | Contents |
|---|---|
| [`sql/`](sql) | Cleaning, features, rule evaluation and dashboard tables |
| [`src/`](src) | Pipeline runner and Tableau extract export |
| [`notebooks/`](notebooks/fraud_analysis.ipynb) | Analysis, charts and conclusions |
| [`tableau/`](tableau) | Packaged workbook |
| [`docs/data_dictionary.md`](docs/data_dictionary.md) | Every field and measure |

## Run it

Tested with Python 3.12.

1. Download the [dataset from Kaggle](https://www.kaggle.com/datasets/kartik2112/fraud-detection) (CC0) and put `fraudTrain.csv` and `fraudTest.csv` in `data/raw/`.
2. Run:

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python src/pipeline.py
python src/export_extract.py
jupyter notebook notebooks/fraud_analysis.ipynb
```

## Limitations

- **The data is simulated.** Patterns are cleaner than in real card traffic, so these results show method, not production performance.
- **The check is not fully blind.** The first profiling pass covered both periods.
- **Small frauds slip through.** Most missed cases are low value.
- **No model is trained.** A classifier with explicit costs for missed fraud and false alarms is the natural next step.

## Author

**Manas Saxena** · [GitHub](https://github.com/ManasSaxena14) · [LinkedIn](https://www.linkedin.com/in/manas-saxena-1b3b27324) · [Portfolio](https://manas-saxena.vercel.app)
