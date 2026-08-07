# Credit Risk Take-Home

This repository contains the completed credit-risk take-home assessment: Section 1 portfolio findings and supporting SQL, plus Section 2 classification and expected-loss modelling notebooks with temporal validation, inference functions, diagnostics, recorded results, and documented limitations.

## Repository structure

```text
Findings.docx                          Section 1 write-up with charts
README.md                              Setup, assumptions, and reproduction instructions
requirements.txt                      Section 2 Python dependencies
csv/                                  Working analytical exports
sql/                                  Canonical findings, data-quality, and exploratory SQL
modelling/is_loss.ipynb                Probability-of-loss modelling
modelling/loss_regression.ipynb        Two-stage expected-dollar-loss modelling
modelling/MODEL_LIMITATIONS.md         Consolidated modelling limitations
modelling/results/                     Recorded metrics, CV folds, and feature importance
data/YHP_credit_assessment_DS.sqlite   Local source database (ignored by Git)
```

The three `sql/finding_*.sql` files are the canonical sources for the Section 1 figures: one script per finding. Each returns one tidy result table containing the measures used by that finding's graphs and narrative.

## Requirements

- SQLite 3.25 or newer; Finding 3 uses window functions.
- Python 3.10 or newer for Section 2.
- A SQLite browser can be used instead of the command line for Section 1.
- No Python environment is required to reproduce only the Section 1 SQL results.

Create and activate a virtual environment from the repository root:

```bash
python -m venv .venv
```

On Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

On macOS or Linux:

```bash
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

## Source data

The supplied assessment database is intentionally excluded from Git. Place it at this path before running either the SQL or notebooks:

```text
data/YHP_credit_assessment_DS.sqlite
```

The original assignment brief and working archive are also excluded to avoid redistributing assessment material unnecessarily.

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
- Finding 3 is a gross-positive-loss view: NULL and negative amounts are floored at zero before ranking loans.
- `loans per active month` divides annual funded-loan count by distinct months present. It does not annualise partial years.
- Results describe associations in the supplied snapshot; they do not establish causality. Vintages may have unequal performance-observation windows.
- `feat_041` is anonymised. Segment D has only 40 loans and is shown for completeness but excluded from the main comparison.

## Data-quality handling

Run `sql/data_quality.sql` for the presentation-ready audit table. Keys and joins are complete; dates and loss flags are valid; four `loss_amount` values are missing; 197 amounts are negative; and the loss flag and dollar amount disagree in 153 cases. In the feature table, 41 of 99 predictor columns contain NULLs, with 21,963 missing cells and `feat_008` missing in 4,563 rows.

These issues are not silently corrected in the source. Each analytical script documents its limited treatment, and the write-up reports frequency (`is_loss`) separately from dollar loss (`loss_amount`).

## dbt decision

dbt is optional in the brief. It is not made a runtime dependency because the source is a local SQLite file and Section 1 is reproducible with four transparent SQL scripts. In production, the queries should become staged dbt models with source tests for uniqueness, non-null keys, accepted `is_loss` values, relationships, and observation-window controls.

## Reproduce Section 2

Start Jupyter from the repository root so the notebooks resolve the database path correctly:

```bash
jupyter lab
```

Open and run all cells in either notebook; they are independent:

- `modelling/is_loss.ipynb` compares logistic regression, random forest, and histogram gradient boosting for `is_loss`. It records expanding-window CV, chronological holdout metrics, calibration, threshold performance, vintage results, feature importance, and the `predict_loss_probability(loan_id)` inference function.
- `modelling/loss_regression.ipynb` implements a two-stage hurdle formulation: positive-loss probability multiplied by conditional severity. It compares Ridge, random forest, and histogram gradient boosting severity models and records CV/test R², MAE, RMSE, tail and portfolio diagnostics, feature importance, and the `predict_dollar_loss(loan_id)` inference function.

Both notebooks retain the original SQLite import section and write reproducible CSV outputs to `modelling/results/`. Their final executed outputs are embedded in the committed notebooks.

## Modelling validation and limitations

- The latest 20% of dated loans is retained as a chronological holdout.
- Hyperparameters and winning algorithms are selected using expanding-window cross-validation rather than holdout results.
- Classification uses balanced class weights and reports AP, ROC-AUC, Brier score, accuracy, balanced accuracy, recall, precision, and F1.
- Dollar loss uses a two-stage occurrence/severity model and reports expected-loss and conditional-severity diagnostics.
- The raw source is not overwritten. Missing, negative, and binary/dollar-conflicting targets are explicitly reported and treated only in documented modelling views.
- `modelling/MODEL_LIMITATIONS.md` records target inconsistency, censoring and maturity risk, temporal drift, anonymized feature-lineage constraints, weak severity signal, and portfolio underprediction.

The inference functions operate after the corresponding notebook has trained its selected model in memory. Persisted production model artifacts are outside this assessment's scope.

## Current scope

Section 1 and Section 2 are complete and reproducible once the supplied SQLite database is placed under `data/`. Earlier exploratory queries are retained under `sql/exploratory/` but are not part of the canonical run path.

The `csv/` folder contains working exports retained for analysis provenance; assessors should use the canonical SQL files or regenerate fresh result CSVs with the commands above.

## Submission packaging

The assessment asks for a single repository or zip. This repository is initialized on `main`; the database, original brief, archive, temporary Word files, notebook checkpoints, virtual environments, and caches are excluded through `.gitignore`. A public GitHub repository is not required unless the employer specifically requests a link.
