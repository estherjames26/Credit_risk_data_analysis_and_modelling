# Model limitations

## Data and target definition

- Four `loss_amount` outcomes are missing, 197 are negative, 133 positive losses have `is_loss = 0`, and 20 non-positive amounts have `is_loss = 1`.
- Negative losses are treated as recoveries and floored to zero only for the non-negative dollar-loss target. The original values remain unchanged.
- The binary notebook retains the supplied `is_loss` label. The dollar hurdle uses `loss_amount > 0` for internal mathematical consistency. These are related but not identical events.
- A production model needs agreed definitions for default, charge-off, recovery, exposure and the outcome-performance window.

## Validation and temporal risk

- The notebooks use expanding-window cross-validation and a latest-period holdout because random splits would mix past and future vintages.
- The data has origination dates but no explicit loan term, maturity status, observation date or fixed performance window. Recent loans may be right-censored or incompletely matured.
- Performance varies across folds and between 2024 and 2025, indicating temporal drift. Thresholds and calibration require continuing monitoring.
- Algorithm and hyperparameter selection use cross-validation only. Locked-test metrics are reported but do not select the winner.

## Classification

- Loss is the minority class. Raw accuracy is misleading because an always-non-loss model has high accuracy and zero loss recall.
- Models are compared using average precision, ROC-AUC, Brier score, balanced accuracy, recall, precision and F1.
- A threshold can exchange precision for recall but cannot improve the underlying ranking signal.
- Probability calibration learned from earlier vintages may drift on later originations.

## Dollar loss

- Dollar losses are zero-inflated and severely right-skewed. The hurdle model separates positive-loss occurrence from conditional severity, but extreme-loss prediction remains weak.
- Near-zero or negative R² means the available predictors explain little future loan-level loss variation under squared error.
- MAE can look acceptable while severe losses and total portfolio loss remain materially underpredicted; RMSE, tail MAE and aggregate loss error must therefore be reviewed together.
- Prediction intervals and tail-risk models are not included.

## Features and deployment

- Predictors are anonymized, so application-time availability and leakage cannot be conclusively audited.
- Calendar and missingness-summary features are transparent, but calendar variables may partially proxy outcome maturity.
- Feature importance is predictive association, not causality.
- Before production use, verify feature lineage, add exposure/recovery information, establish mature outcome windows, test fairness and stability, set decisions from financial costs, and monitor drift and calibration.
