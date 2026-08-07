# Credit Risk Take-Home

This repository contains the Section 1 portfolio findings, the SQLite queries behind every chart and table, a data-quality audit, and the Section 2 modelling notebooks.

## Repository structure

```text
Findings.docx                         Section 1 write-up with original graphs
data/YHP_credit_assessment_DS.sqlite  Working copy of the source database
sql/finding_1_portfolio_growth_and_loss.sql
sql/finding_2_segment_frequency_and_severity.sql
sql/finding_3_loss_concentration.sql
sql/data_quality.sql
scripts/update_findings_minimal.py    Applies text/table corrections without replacing graphs
modelling/                            Section 2 notebooks (work in progress)
og_info/                              Original brief and original database
```

The three `finding_*.sql` files are the canonical source for the figures: one script per finding. Each returns one tidy result table containing both measures used by that finding's original graph pair and narrative.

## Requirements

- SQLite 3.25 or newer (window functions are used in Finding 3).
- No Python environment is required to reproduce the Section 1 SQL results.
- A SQLite browser can be used instead of the command line.

## Reproduce Section 1

Run from the repository root:

```bash
sqlite3 -header -csv data/YHP_credit_assessment_DS.sqlite < sql/finding_1_portfolio_growth_and_loss.sql > finding_1_results.csv
sqlite3 -header -csv data/YHP_credit_assessment_DS.sqlite < sql/finding_2_segment_frequency_and_severity.sql > finding_2_results.csv
sqlite3 -header -csv data/YHP_credit_assessment_DS.sqlite < sql/finding_3_loss_concentration.sql > finding_3_results.csv
sqlite3 -header -csv data/YHP_credit_assessment_DS.sqlite < sql/data_quality.sql > data_quality_results.csv
```

On Windows PowerShell, use this form and repeat it with each SQL filename:

```powershell
Get-Content sql/finding_1_portfolio_growth_and_loss.sql | sqlite3 -header -csv data/YHP_credit_assessment_DS.sqlite | Set-Content finding_1_results.csv
```

Running the SQL directly in a SQLite GUI produces the same result tables.

## SQL-to-figure mapping

| Finding script | Original figures | Columns plotted |
|---|---|---|
| `finding_1_portfolio_growth_and_loss.sql` | Figures 1 and 2 | `loans_per_active_month`; `avg_recorded_loss_per_funded_loan_usd` |
| `finding_2_segment_frequency_and_severity.sql` | Figures 3 and 4 | `flagged_loss_rate_pct`; `avg_recorded_loss_per_funded_loan_usd` |
| `finding_3_loss_concentration.sql` | Figures 5 and 6 | `average_gross_loss_per_loan_usd`; `share_of_portfolio_gross_positive_loss_pct` |

The original embedded graphs are preserved. The raw-data calculation for 2025 is 1,473 / 12 = 122.75 loans per active month, which SQLite displays as 122.8 to one decimal; the working graph displays 122.7. This 0.1 display difference does not affect the finding and is disclosed rather than forcing the SQL to reproduce an incorrect rounding result.

## Metric definitions and assumptions

- `flagged loss rate` is the mean of binary `is_loss`.
- `average recorded loss per funded loan` averages `loss_amount` across all funded loans, treating the four NULL amounts as zero.
- `net recorded loss` retains negative amounts, which may be recoveries or accounting adjustments.
- Finding 3 is a **gross positive loss** view: NULL and negative amounts are floored at zero before ranking loans.
- `loans per active month` divides annual funded-loan count by distinct months present. It does not annualise partial years.
- Results describe associations in the supplied snapshot; they do not establish causality. Vintages may have unequal performance-observation windows.
- `feat_041` is anonymised. Segment D has only 40 loans and is shown for completeness but excluded from the main comparison.

## Data-quality handling

Run `sql/data_quality.sql` for the presentation-ready audit table. Keys and joins are complete; dates and loss flags are valid; four `loss_amount` values are missing; 197 amounts are negative; and the loss flag and dollar amount disagree in 153 cases. In the feature table, 41 of 99 predictor columns contain NULLs (21,963 missing cells), with `feat_008` missing in 4,563 rows.

These issues are not silently corrected in the source. Each analytical script documents its limited treatment, and the write-up reports frequency (`is_loss`) separately from dollar loss (`loss_amount`).

## dbt decision

dbt is optional in the brief. It is not made a runtime dependency here because the source is a local SQLite file and Section 1 is reproducible with four transparent SQL scripts. In production, the queries should become staged dbt models with source tests for uniqueness, non-null keys, accepted `is_loss` values, relationships, and observation-window controls.

## Current scope

Section 1 is self-contained and reproducible. Earlier exploratory queries are retained under `sql/exploratory/` but are not part of the canonical run path. The notebooks under `modelling/` belong to Section 2 and still need an environment file, methodology/results note, saved model artefacts, and inference entry point before the full take-home is submitted.

The `csv/` folder contains working exports retained for analysis provenance; assessors should use the canonical SQL files or regenerate fresh result CSVs with the commands above.

## Submission packaging

The assessment asks for a single repository **or** zip. This folder is a complete repository-shaped submission, but it has not yet been initialised as a Git repository. Before submitting, either zip the folder (excluding `archive/`) or initialise Git, review the files, and commit them. A public GitHub repository is not required unless the employer specifically requests a link.
