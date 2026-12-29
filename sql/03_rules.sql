-- Screening rules a review team could run without a model.
create or replace view rule_flags as
select
    txn_id, sample, amount, is_fraud,
    amount >= 500                                                          as r1_high_value,
    amount >= 200 and day_part like 'Night%'                               as r2_night_spend,
    category in ('shopping_net','misc_net','grocery_pos') and amount >= 200 as r3_risky_category,
    coalesce(amount_vs_card_avg >= 5, false) and amount >= 200             as r4_unusual_for_card
from features;

create or replace table rule_performance as
with long as (
    select sample, amount, is_fraud, 'R1  Amount $500 or more' as rule, r1_high_value as hit from rule_flags
    union all select sample, amount, is_fraud, 'R2  Night spend $200+', r2_night_spend from rule_flags
    union all select sample, amount, is_fraud, 'R3  Risky category $200+', r3_risky_category from rule_flags
    union all select sample, amount, is_fraud, 'R4  5x card average and $200+', r4_unusual_for_card from rule_flags
    union all select sample, amount, is_fraud, 'Any two or more rules',
        (r1_high_value::int + r2_night_spend::int + r3_risky_category::int + r4_unusual_for_card::int) >= 2 from rule_flags
    union all select sample, amount, is_fraud, 'Any rule',
        r1_high_value or r2_night_spend or r3_risky_category or r4_unusual_for_card from rule_flags
)
select
    rule,
    sample,
    count(*) filter (where hit)                                            as flagged,
    count(*) filter (where hit) / count(*)                                 as flag_rate,
    count(*) filter (where hit and is_fraud = 1)                           as caught,
    count(*) filter (where hit and is_fraud = 1) / nullif(count(*) filter (where hit), 0) as precision,
    count(*) filter (where hit and is_fraud = 1) / sum(is_fraud)           as recall,
    sum(amount) filter (where hit and is_fraud = 1) / sum(amount) filter (where is_fraud = 1) as value_recall
from long
group by rule, sample
order by rule, sample;
