create or replace view features as
select
    *,
    case
        when amount < 50   then '1. Under $50'
        when amount < 200  then '2. $50-199'
        when amount < 500  then '3. $200-499'
        when amount < 1000 then '4. $500-999'
        else                    '5. $1,000+'
    end as amount_band,
    case
        when age < 25 then '18-24'
        when age < 35 then '25-34'
        when age < 50 then '35-49'
        when age < 65 then '50-64'
        else               '65+'
    end as age_band,
    case when txn_hour >= 22 or txn_hour < 4 then 'Night (10pm-4am)' else 'Day (4am-10pm)' end as day_part,
    amount / nullif(card_avg_before, 0) as amount_vs_card_avg
from transactions;
