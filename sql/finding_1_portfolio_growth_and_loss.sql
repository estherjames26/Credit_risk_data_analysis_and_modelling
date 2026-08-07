-- Finding 1: portfolio expansion coincided with higher recorded losses.
-- One row per origination year; this result supplies both Finding 1 charts.
-- loss_amount NULLs are treated as zero for portfolio-level dollar summaries.

select
    substr(received_date, 1, 4) as origination_year,
    min(received_date) as first_received_date,
    max(received_date) as last_received_date,
    count(*) as funded_loans,
    count(distinct substr(received_date, 1, 7)) as active_months,
    round(1.0 * count(*) / nullif(count(distinct substr(received_date, 1, 7)), 0), 1) as loans_per_active_month,
    sum(is_loss) as flagged_loss_loans,
    round(100.0 * avg(is_loss), 2) as flagged_loss_rate_pct,
    round(sum(coalesce(loss_amount, 0)), 2) as net_recorded_loss_usd,
    round(avg(coalesce(loss_amount, 0)), 2) as avg_recorded_loss_per_funded_loan_usd
from loans
group by substr(received_date, 1, 4)
order by origination_year;
