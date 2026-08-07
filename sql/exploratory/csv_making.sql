-- Finding 1: origination volume and credit performance by year

select
    substr(received_date, 1, 4) as origination_year,
    count(*) as loan_count,
    count(distinct substr(received_date, 1, 7)) as months_present,

    round(
        1.0 * count(*) /
        count(distinct substr(received_date, 1, 7)),
        1
    ) as loans_per_active_month,

    sum(is_loss) as loss_count,

    round(
        100.0 * avg(is_loss),
        2
    ) as loss_rate_pct,

    round(
        sum(coalesce(loss_amount, 0)),
        2
    ) as total_loss,

    round(
        avg(coalesce(loss_amount, 0)),
        2
    ) as average_loss_per_loan,

    round(
        avg(
            case
                when is_loss = 1 then loss_amount
            end
        ),
        2
    ) as average_loss_when_flagged

from loans
group by substr(received_date, 1, 4)
order by origination_year;



-- Finding 2: frequency, severity and loss concentration by segment

with portfolio_totals as (
    select
        count(*) as total_loans,
        sum(coalesce(loss_amount, 0)) as portfolio_total_loss
    from loans
)

select
    f.feat_041 as segment,
    count(*) as loan_count,
    sum(l.is_loss) as loss_count,

    round(
        100.0 * count(*) / p.total_loans,
        2
    ) as share_of_loans_pct,

    round(
        100.0 * avg(l.is_loss),
        2
    ) as loss_rate_pct,

    round(
        avg(coalesce(l.loss_amount, 0)),
        2
    ) as average_loss_per_loan,

    round(
        avg(
            case
                when l.is_loss = 1 then l.loss_amount
            end
        ),
        2
    ) as average_loss_when_flagged,

    round(
        sum(coalesce(l.loss_amount, 0)),
        2
    ) as total_loss,

    round(
        100.0 * sum(coalesce(l.loss_amount, 0)) /
        p.portfolio_total_loss,
        2
    ) as share_of_total_loss_pct

from loans l
join loan_features f
    on l.loan_id = f.loan_id
cross join portfolio_totals p
group by
    f.feat_041,
    p.total_loans,
    p.portfolio_total_loss
order by average_loss_per_loan desc;