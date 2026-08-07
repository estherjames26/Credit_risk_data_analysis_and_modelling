-- sqlite

with segment_sizes as (
    select
        feat_001 as segment,
        count(*) as loan_count
    from loan_features
    group by feat_001
)
select
    count(*) as total_segments,
    sum(case when loan_count >= 50 then 1 else 0 end) as segments_with_50_plus,
    sum(case when loan_count >= 100 then 1 else 0 end) as segments_with_100_plus,
    sum(case when loan_count >= 200 then 1 else 0 end) as segments_with_200_plus,
    max(loan_count) as largest_segment_size
from segment_sizes;

select
    f.feat_001 as segment,
    count(*) as loan_count,
    sum(l.is_loss) as loss_count,
    round(100.0 * avg(l.is_loss), 2) as loss_rate_pct,
    round(
        avg(coalesce(l.loss_amount, 0)),
        2
    ) as average_loss_per_loan,
    round(
        avg(case when l.is_loss = 1 then l.loss_amount end),
        2
    ) as average_loss_when_flagged,
    round(sum(coalesce(l.loss_amount, 0)), 2) as total_loss
from loans l
join loan_features f
    on l.loan_id = f.loan_id
group by f.feat_001
having count(*) >= 100
order by average_loss_per_loan desc
limit 10;

select
    f.feat_001 as segment,

    case
        when substr(l.received_date, 1, 4) <= '2022'
            then '2018-2022'
        else '2023-2025'
    end as period,

    count(*) as loan_count,
    sum(l.is_loss) as loss_count,
    round(100.0 * avg(l.is_loss), 2) as loss_rate_pct,
    round(
        avg(coalesce(l.loss_amount, 0)),
        2
    ) as average_loss_per_loan

from loans l
join loan_features f
    on l.loan_id = f.loan_id
where f.feat_001 in ('IND_019', 'IND_043', 'IND_183')
group by
    f.feat_001,
    case
        when substr(l.received_date, 1, 4) <= '2022'
            then '2018-2022'
        else '2023-2025'
    end
order by segment, period;

select
    case
        when substr(received_date, 1, 4) <= '2022'
            then '2018-2022'
        else '2023-2025'
    end as period,

    count(*) as loan_count,
    round(100.0 * avg(is_loss), 2) as portfolio_loss_rate_pct,
    round(
        avg(coalesce(loss_amount, 0)),
        2
    ) as portfolio_average_loss_per_loan

from loans
group by
    case
        when substr(received_date, 1, 4) <= '2022'
            then '2018-2022'
        else '2023-2025'
    end
order by period;

/*
Candidate finding:
IND_019 shows a sharp and persistent concentration of credit risk.
Its loss rate increased from 22.38% in 2018-2022 to 40.80% in
2023-2025, an increase of 18.42 percentage points. Over the same
periods, the overall portfolio loss rate increased by only 7.26
percentage points.

IND_019's average loss per funded loan increased from $10,312 to
$23,419, a 127% increase, compared with a 35% portfolio-wide increase.

Why it matters:
The lender should investigate whether underwriting criteria, pricing,
exposure limits or borrower composition changed within this segment.
A targeted review could produce more value than a portfolio-wide
policy change.

Caveats:
feat_001 is anonymised, so the business meaning of IND_019 is unknown.
The periods have different loan-maturity profiles and incomplete data
coverage before 2023. This segment was selected after examining many
categories, so the result should be validated on additional data.
The analysis demonstrates association, not causation.
*/