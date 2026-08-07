-- sqlite

select
    min(received_date) as earliest_date,
    max(received_date) as latest_date,
    count(distinct substr(received_date, 1, 4)) as number_of_years
from loans;

select
    substr(received_date, 1, 4) as origination_year,
    count(*) as loan_count,
    sum(is_loss) as loss_count,
    round(100.0 * avg(is_loss), 2) as loss_rate_pct,
    round(sum(coalesce(loss_amount, 0)), 2) as total_loss,
    round(
        avg(coalesce(loss_amount, 0)),
        2
    ) as average_loss_per_loan,
    round(
        avg(case when is_loss = 1 then loss_amount end),
        2
    ) as average_loss_when_flagged
from loans
group by substr(received_date, 1, 4)
order by origination_year;

/*
Candidate finding:
Origination activity expanded materially after 2020, reaching
204.3 loans per active month in 2023, approximately 2.6 times
the 2019 rate. Volume then declined in 2024 and 2025.

Why it matters:
Rapid portfolio growth can place pressure on underwriting operations,
portfolio concentration, staffing and monitoring. The lender should
check whether credit standards or applicant mix changed during the
expansion.

Caveats:
The dataset has incomplete coverage in 2018, 2021 and 2022, including
a gap between March 2021 and March 2022. The analysis describes the
observed dataset and does not establish that the pandemic caused the
change.
*/

select
    substr(received_date, 1, 4) as origination_year,
    min(received_date) as first_date,
    max(received_date) as last_date,
    count(distinct substr(received_date, 1, 7)) as months_present,
    count(*) as loan_count
from loans
group by substr(received_date, 1, 4)
order by origination_year;

select
    substr(received_date, 1, 4) as origination_year,
    count(*) as loan_count,
    count(distinct substr(received_date, 1, 7)) as months_present,
    round(
        1.0 * count(*) /
        count(distinct substr(received_date, 1, 7)),
        1
    ) as loans_per_active_month
from loans
group by substr(received_date, 1, 4)
order by origination_year;