-- sqlite

select
    count(distinct feat_001) as feat_001_categories,
    count(distinct feat_003) as feat_003_categories,
    count(distinct feat_041) as feat_041_categories,

    sum(case when feat_001 is null then 1 else 0 end) as feat_001_nulls,
    sum(case when feat_003 is null then 1 else 0 end) as feat_003_nulls,
    sum(case when feat_041 is null then 1 else 0 end) as feat_041_nulls

from loan_features;

select
    feat_041 as segment,
    count(*) as loan_count,
    round(100.0 * count(*) / 10000, 2) as portfolio_share_pct
from loan_features
group by feat_041
order by loan_count desc;

select
    f.feat_041 as segment,
    count(*) as loan_count,
    sum(l.is_loss) as loss_count,
    round(100.0 * avg(l.is_loss), 2) as loss_rate_pct,
    round(sum(coalesce(l.loss_amount, 0)), 2) as total_loss,
    round(
        avg(coalesce(l.loss_amount, 0)),
        2
    ) as average_loss_per_loan,
    round(
        avg(case when l.is_loss = 1 then l.loss_amount end),
        2
    ) as average_loss_when_flagged
from loans l
join loan_features f
    on l.loan_id = f.loan_id
group by f.feat_041
order by loss_rate_pct desc;


select
    f.feat_041 as segment,
    count(*) as loan_count,

    round(
        100.0 * count(*) /
        (select count(*) from loans),
        2
    ) as share_of_loans_pct,

    round(
        sum(coalesce(l.loss_amount, 0)),
        2
    ) as total_loss,

    round(
        100.0 * sum(coalesce(l.loss_amount, 0)) /
        (select sum(coalesce(loss_amount, 0)) from loans),
        2
    ) as share_of_total_loss_pct

from loans l
join loan_features f
    on l.loan_id = f.loan_id
group by f.feat_041
order by total_loss desc;

/*
Finding:
Risk frequency and severity differ across feat_041 segments. Segment A
has a higher observed loss rate than B (22.56% versus 19.46%), but
Segment B's flagged losses are around 32% more severe ($39,371 versus
$29,937). As a result, B accounts for 36.17% of portfolio losses while
representing only 31.65% of loans.

Why it matters:
Managing the portfolio using default frequency alone could understate
the financial risk of Segment B. Pricing, loan limits, reserves and
monitoring should consider both probability and loss severity.

Caveats:
feat_041 is anonymised, so its business meaning is unknown. This is an
observed association, not evidence that the segment itself causes loss.
Segment D has only 40 loans and is too small for a reliable comparison.
*/