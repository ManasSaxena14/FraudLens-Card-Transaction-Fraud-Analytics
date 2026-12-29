-- Aggregates that feed the workbook. Rates are computed in Tableau from the sums.
create or replace view category_names as
select * from (values
    ('shopping_net', 'Shopping (online)'), ('shopping_pos', 'Shopping (in store)'),
    ('misc_net', 'Miscellaneous (online)'), ('misc_pos', 'Miscellaneous (in store)'),
    ('grocery_pos', 'Grocery (in store)'), ('grocery_net', 'Grocery (online)'),
    ('gas_transport', 'Gas and transport'), ('food_dining', 'Food and dining'),
    ('entertainment', 'Entertainment'), ('home', 'Home'), ('kids_pets', 'Kids and pets'),
    ('personal_care', 'Personal care'), ('health_fitness', 'Health and fitness'), ('travel', 'Travel')
) as t(category, label);

create or replace table fraud_cube as
select
    txn_month, n.label as category, 'United States' as country, state, txn_hour, day_part, amount_band, age_band,
    case gender when 'F' then 'Female' when 'M' then 'Male' else gender end as gender,
    count(*)                                  as txns,
    sum(is_fraud)                             as fraud_txns,
    round(sum(amount), 2)                     as amount,
    round(sum(amount * is_fraud), 2)          as fraud_amount
from features join category_names n using (category)
group by all;

create or replace table merchant_risk as
select
    merchant, n.label as category,
    count(*)                          as txns,
    sum(is_fraud)                     as fraud_txns,
    round(sum(amount), 2)             as amount,
    round(sum(amount * is_fraud), 2)  as fraud_amount
from features join category_names n using (category)
group by merchant, n.label;

-- How far each payment sits from the card's own earlier average.
create or replace table behaviour as
select
    case
        when amount_vs_card_avg is null then '0. First payment'
        when amount_vs_card_avg < 1  then '1. Below average'
        when amount_vs_card_avg < 2  then '2. 1x to 2x'
        when amount_vs_card_avg < 5  then '3. 2x to 5x'
        when amount_vs_card_avg < 10 then '4. 5x to 10x'
        else                              '5. 10x or more'
    end                                       as spend_multiple,
    count(*)                                  as txns,
    sum(is_fraud)                             as fraud_txns,
    round(sum(amount), 2)                     as amount,
    round(sum(amount * is_fraud), 2)          as fraud_amount
from features
group by all;
