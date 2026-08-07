-- Finding 2: loss frequency and dollar severity rank feat_041 segments differently.
-- One row per segment; this result supplies both Finding 2 charts and comparison text.
-- Segment D is retained for transparency but should be interpreted cautiously (n=40).

with portfolio as (
    select count(*) as funded_loans,
           sum(coalesce(loss_amount, 0)) as net_recorded_loss_usd
    from loans
)
select
    f.feat_041 as segment,
    count(*) as funded_loans,
    sum(l.is_loss) as flagged_loss_loans,
    round(100.0 * count(*) / p.funded_loans, 2) as portfolio_loan_share_pct,
    round(100.0 * avg(l.is_loss), 2) as flagged_loss_rate_pct,
    round(avg(coalesce(l.loss_amount, 0)), 2) as avg_recorded_loss_per_funded_loan_usd,
    round(avg(case when l.is_loss = 1 then l.loss_amount end), 2) as avg_recorded_loss_per_flagged_loan_usd,
    round(sum(coalesce(l.loss_amount, 0)), 2) as net_recorded_loss_usd,
    round(100.0 * sum(coalesce(l.loss_amount, 0)) / nullif(p.net_recorded_loss_usd, 0), 2)
        as portfolio_net_recorded_loss_share_pct
from loans as l
join loan_features as f on l.loan_id = f.loan_id
cross join portfolio as p
group by f.feat_041, p.funded_loans, p.net_recorded_loss_usd
order by f.feat_041;
