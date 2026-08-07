-- Finding 3: gross positive loss concentration by non-overlapping loan bands.
-- This single result table supplies both original Finding 3 graphs:
-- Figure 5 uses average_gross_loss_per_loan_usd.
-- Figure 6 uses share_of_portfolio_gross_positive_loss_pct.

with prepared_loans as (
    select
        loan_id,
        case when loss_amount > 0 then loss_amount else 0 end as gross_positive_loss_usd
    from loans
),
ranked_loans as (
    select
        loan_id,
        gross_positive_loss_usd,
        row_number() over (
            order by gross_positive_loss_usd desc, loan_id
        ) as loss_rank,
        count(*) over () as portfolio_loan_count,
        sum(gross_positive_loss_usd) over () as portfolio_gross_positive_loss_usd
    from prepared_loans
),
banded_loans as (
    select
        *,
        case
            when loss_rank <= cast((portfolio_loan_count * 1 + 99) / 100 as integer) then 1
            when loss_rank <= cast((portfolio_loan_count * 5 + 99) / 100 as integer) then 2
            when loss_rank <= cast((portfolio_loan_count * 10 + 99) / 100 as integer) then 3
            when loss_rank <= cast((portfolio_loan_count * 20 + 99) / 100 as integer) then 4
            when loss_rank <= cast((portfolio_loan_count * 25 + 99) / 100 as integer) then 5
            when loss_rank <= cast((portfolio_loan_count * 50 + 99) / 100 as integer) then 6
            else 7
        end as band_order,
        case
            when loss_rank <= cast((portfolio_loan_count * 1 + 99) / 100 as integer) then 'Top 1%'
            when loss_rank <= cast((portfolio_loan_count * 5 + 99) / 100 as integer) then '2-5%'
            when loss_rank <= cast((portfolio_loan_count * 10 + 99) / 100 as integer) then '6-10%'
            when loss_rank <= cast((portfolio_loan_count * 20 + 99) / 100 as integer) then '11-20%'
            when loss_rank <= cast((portfolio_loan_count * 25 + 99) / 100 as integer) then '21-25%'
            when loss_rank <= cast((portfolio_loan_count * 50 + 99) / 100 as integer) then '26-50%'
            else 'Bottom 50%'
        end as loan_percentile_band
    from ranked_loans
)
select
    loan_percentile_band,
    count(*) as funded_loans,
    round(avg(gross_positive_loss_usd), 2) as average_gross_loss_per_loan_usd,
    round(
        100.0 * sum(gross_positive_loss_usd) /
        nullif(max(portfolio_gross_positive_loss_usd), 0),
        2
    ) as share_of_portfolio_gross_positive_loss_pct
from banded_loans
group by band_order, loan_percentile_band
order by band_order;
