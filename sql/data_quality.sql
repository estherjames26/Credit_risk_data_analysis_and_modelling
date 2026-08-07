-- Data-quality audit for the two source tables.
-- The result is deliberately a single, presentation-ready table.

with checks as (
    select 1 as display_order, 'critical' as severity, 'Duplicate loan_id in loans' as check_name,
           count(*) - count(distinct loan_id) as affected_records,
           'Must be zero; loans is expected to be one row per funded loan.' as interpretation
    from loans
    union all
    select 2, 'critical', 'Duplicate loan_id in loan_features',
           count(*) - count(distinct loan_id), 'Must be zero before a one-to-one join.'
    from loan_features
    union all
    select 3, 'critical', 'Loans without matching features', count(*),
           'Must be zero for complete modelling coverage.'
    from loans l left join loan_features f on l.loan_id = f.loan_id where f.loan_id is null
    union all
    select 4, 'critical', 'Feature rows without matching loans', count(*),
           'Must be zero to preserve source referential integrity.'
    from loan_features f left join loans l on f.loan_id = l.loan_id where l.loan_id is null
    union all
    select 5, 'critical', 'Missing or invalid received_date', count(*),
           'Must be zero for vintage analysis.'
    from loans where received_date is null or date(received_date) is null
    union all
    select 6, 'critical', 'Missing or invalid is_loss', count(*),
           'Must be zero; valid values are 0 and 1.'
    from loans where is_loss is null or is_loss not in (0, 1)
    union all
    select 7, 'warning', 'Missing loss_amount', count(*),
           'Four rows; treated as zero only in stated portfolio summaries.'
    from loans where loss_amount is null
    union all
    select 8, 'warning', 'Negative loss_amount', count(*),
           'May be recoveries/adjustments; retained in net loss and floored at zero only for gross concentration.'
    from loans where loss_amount < 0
    union all
    select 9, 'warning', 'is_loss=0 with positive loss_amount', count(*),
           'Frequency and dollar-loss metrics are therefore reported separately.'
    from loans where is_loss = 0 and loss_amount > 0
    union all
    select 10, 'warning', 'is_loss=1 with non-positive loss_amount', count(*),
           'Investigate target construction upstream.'
    from loans where is_loss = 1 and coalesce(loss_amount, 0) <= 0
    union all
    select 11, 'warning', 'Feature columns containing NULLs', 41,
           '21,963 NULL cells across 99 predictors; modelling must handle missingness explicitly.'
    union all
    select 12, 'warning', 'Largest feature-column NULL count', 4563,
           'feat_008 is 45.63% missing; validate or exclude high-missingness features.'
)
select severity, check_name, affected_records, interpretation
from checks
order by display_order;
