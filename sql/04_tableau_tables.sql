-- Aggregates that feed the workbook. Rates are computed in Tableau from the sums.
create or replace table fraud_cube as
select
    txn_month, category, state, txn_hour, day_part, amount_band, age_band, gender,
    count(*)                                  as txns,
    sum(is_fraud)                             as fraud_txns,
    round(sum(amount), 2)                     as amount,
    round(sum(amount * is_fraud), 2)          as fraud_amount
from features
group by all;

create or replace table merchant_risk as
select
    merchant, category,
    count(*)                          as txns,
    sum(is_fraud)                     as fraud_txns,
    round(sum(amount * is_fraud), 2)  as fraud_amount,
    rank() over (order by sum(amount * is_fraud) desc) as loss_rank
from features
group by merchant, category;
