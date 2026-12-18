# Implementation Roadmap

## Product vision

Build a reproducible retail intelligence application that turns Online Retail II transaction data into trusted business metrics, customer insights, predictive signals, and clear actions.

## Guiding principles

- Build a reliable data pipeline before training models.
- Keep exploratory notebooks, reusable application code, and SQL responsibilities separate.
- Define every KPI's transaction scope and observation window.
- Prevent target leakage in all predictive tasks.
- Preserve raw data and make cleaning decisions auditable.
- Prefer a simple modular monolith over premature distributed infrastructure.

## Delivery milestones

### Milestone 1: Repository foundation

Scope:
- Establish the package layout and configuration conventions.
- Document local data placement and safe handling.
- Define the end-to-end architecture and development workflow.

Acceptance criteria:
- A new contributor understands the project from the README.
- Local data and secrets are excluded from version control.
- Configuration contains defaults only, not credentials.

Status: In progress.

### Milestone 2: Reproducible data engineering

Scope:
- Implement CSV and Excel ingestion.
- Implement deterministic cleaning and transaction classification.
- Implement data-quality validation and a machine-readable validation report.
- Preserve raw input and write processed output to a separate location.

Acceptance criteria:
- Pipeline runs from a documented command.
- Input row count, output row count, rejected rows, and key quality checks are recorded.
- Cleaning functions are unit tested.
- Transaction classes include the actual project values and explicitly handle negative prices, negative quantities, cancellations, and bad-debt records.
- No unverified cancellation-to-purchase match is asserted.

### Milestone 3: Database layer

Scope:
- Create MySQL schema and staging tables.
- Load processed data with explicit column mappings.
- Normalize customer identifiers and date/numeric types.
- Add indexes based on query patterns.

Acceptance criteria:
- Schema creation and loading steps are documented and repeatable.
- CSV column order cannot silently shift values into the wrong SQL columns.
- Staging row counts reconcile with processed-file counts.
- Destructive reset operations are isolated from normal ingestion scripts.

### Milestone 4: Reusable business analytics

Scope:
- Revenue and average-order-value metrics.
- Product and country performance.
- Customer cohorts, retention, and repeat purchase analysis.
- RFM segmentation.
- Cancellation and adjustment analysis.

Acceptance criteria:
- Each metric defines its population, date window, and treatment of adjustments.
- Existing notebook findings are migrated into tested functions.
- SQL and Python results reconcile for selected metrics.

### Milestone 5: Customer churn prediction

Scope:
- Define a customer observation window and future prediction window.
- Build customer-level features using only information available at prediction time.
- Create churn labels using an explicit inactivity definition.
- Train a baseline model and compare at least one stronger model.
- Evaluate ranking and calibration, not accuracy alone.

Acceptance criteria:
- Train/validation/test splits respect time.
- No future information enters features.
- Report precision, recall, F1, ROC-AUC, PR-AUC, and threshold trade-offs as appropriate.
- Explain limitations and intended business use.

### Milestone 6: Customer lifetime value

Scope:
- Establish a transparent baseline CLV definition.
- Compare a simple historical-value baseline with a suitable predictive approach.
- Evaluate predictions on a later holdout period.

Acceptance criteria:
- Prediction horizon and monetary definition are explicit.
- Evaluation uses a time-based holdout.
- Model performance is compared with the baseline.

### Milestone 7: Revenue forecasting

Scope:
- Build a monthly revenue time series with a documented adjustment policy.
- Establish seasonal-naive and other simple baselines.
- Evaluate forecasting models with rolling-origin backtesting.

Acceptance criteria:
- No random train/test split for time series.
- Report MAE and WAPE or another justified scale-aware metric.
- Forecast scope and uncertainty limitations are documented.

### Milestone 8: Business dashboard

Scope:
- Executive KPI overview.
- Revenue and product performance.
- Customer segments and retention.
- Cancellation intelligence.
- Model outputs and explanations.

Acceptance criteria:
- Dashboard reads prepared data or model outputs, not notebook state.
- Filters behave consistently.
- Each page explains metric definitions.
- No customer-level personal data is unnecessarily exposed.

### Milestone 9: Quality and operational readiness

Scope:
- Automated unit and integration tests.
- Structured logging and clear error messages.
- Reproducible dependency setup.
- Data and model validation checks.

Acceptance criteria:
- Tests run with one documented command.
- Critical data transformations and feature calculations have coverage.
- Failures are actionable and do not silently produce misleading outputs.

### Milestone 10: Portfolio delivery

Scope:
- Deployment and environment configuration.
- Screenshots or demo walkthrough.
- Model cards and business findings.
- Final architecture and reproducibility documentation.

Acceptance criteria:
- A reviewer can understand the problem, reproduce the pipeline with the dataset, inspect evaluation results, and use the dashboard.
- Limitations and assumptions are visible.

## Recommended implementation order

1. Finish the repository foundation.
2. Build and test ingestion, cleaning, and validation.
3. Build MySQL schema and repeatable loading.
4. Migrate analytics into reusable modules.
5. Build churn prediction.
6. Build CLV estimation.
7. Build revenue forecasting.
8. Build the dashboard.
9. Add operational checks and deployment.
10. Publish the portfolio walkthrough.

## First implementation task: data pipeline contract

Before writing cleaning code, lock down the input and output contract.

Input:
- Original Online Retail II workbook or a prepared CSV.
- Source data remains unchanged.

Output:
- A processed transaction file with a documented, stable column schema.
- A validation report containing row counts, missingness, duplicate counts, invalid values, and transaction-class counts.

Required decisions:
- Preserve source columns and add derived columns explicitly.
- Treat duplicate records as investigation candidates, not automatic deletions.
- Classify cancellation, bad debt, negative-quantity adjustment, negative-price, and regular records with an explicit precedence.
- Do not silently convert missing customer IDs into fabricated customer identifiers.
- Document revenue scope separately from raw signed transaction value.

Definition of done:
- Contract documented.
- Pipeline modules implemented.
- Tests cover normal rows and important edge cases.
- Running the pipeline twice with the same input produces the same output and validation summary.
