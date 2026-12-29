-- Clean, anonymised transaction table. Names, street addresses, dates of birth
-- and card numbers are never carried past this step.
create or replace table transactions as
with raw as (
    select *, case when filename like '%fraudTest%' then 'holdout' else 'design' end as sample
    from read_csv(['data/raw/fraudTrain.csv', 'data/raw/fraudTest.csv'], filename = true)
),
base as (
    select
        trans_num                                    as txn_id,
        dense_rank() over (order by cc_num)          as card_id,
        trans_date_trans_time                        as txn_time,
        sample,
        replace(merchant, 'fraud_', '')              as merchant,   -- prefix is on every row
        category,
        amt                                          as amount,
        gender,
        state,
        city_pop,
        date_diff('year', dob, trans_date_trans_time) as age,
        is_fraud
    from raw
)
select
    *,
    hour(txn_time)                          as txn_hour,
    date_trunc('month', txn_time)::date     as txn_month,
    -- card behaviour, using only what was known before this transaction
    count(*) over (
        partition by card_id order by txn_time
        range between interval 24 hours preceding and interval 1 second preceding
    )                                       as txns_prior_24h,
    avg(amount) over (
        partition by card_id order by txn_time
        rows between unbounded preceding and 1 preceding
    )                                       as card_avg_before
from base;
