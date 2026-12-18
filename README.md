# Retail Revenue & Customer Intelligence Engine

An end-to-end data science project for analyzing retail performance, understanding customer behavior, identifying revenue leakage, and developing predictive customer intelligence.

## Project objectives

- Build a reproducible data ingestion, cleaning, and validation pipeline.
- Analyze revenue, products, customers, retention, and cancellations.
- Build customer-level features and RFM segmentation.
- Develop and evaluate customer churn and lifetime value models.
- Forecast retail revenue.
- Present business findings through an interactive dashboard.

## Architecture

```text
Raw Online Retail II data
          |
          v
Data ingestion
          |
          v
Cleaning and data-quality validation
          |
          v
Processed transaction dataset
          |
          +----------------------+
          |                      |
          v                      v
     MySQL storage         Feature engineering
          |                      |
          v                      v
   SQL analytics          Analytics and ML
          |                      |
          +-----------+----------+
                      |
                      v
             Streamlit dashboard
                      |
                      v
          Reports and business actions

Cross-cutting: configuration, logging, tests, documentation
```

## Repository structure

```text
config/       Runtime configuration
data/         Local raw and processed data (not committed)
docs/         Architecture, roadmap, and data contracts
notebooks/    Exploration and experiments
src/          Reusable Python application code
sql/          Database schema and analytical queries
dashboard/    Streamlit application
tests/        Automated tests
reports/      Business findings and model reports
```

The repository is being migrated incrementally. Existing notebooks and SQL files remain the reference until their reusable logic is moved into tested modules.

## Implementation roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) for phased milestones, scope, and acceptance criteria.

The first engineering deliverable is defined in [docs/DATA_CONTRACT.md](docs/DATA_CONTRACT.md). It specifies the expected transaction schema, classification policy, duplicate and missing-value handling, and validation report.

## Data

The project uses the Online Retail II dataset. Place the source workbook or an authorized copy of the cleaned transaction CSV under the local `data/raw/` or `data/processed/` directory. See [data/README.md](data/README.md).

Do not commit raw customer-level data, credentials, database dumps, or other sensitive files.

## Setup

Use Python 3.10 or later.

```bash
python -m venv .venv
```

Activate the environment, then install dependencies:

```bash
pip install -r requirements.txt
```

Configuration defaults are documented in [config/config.yaml](config/config.yaml). Database credentials should be supplied through environment variables, never stored in the YAML file.

## Current implementation status

- [x] Initial architecture and repository conventions
- [x] Phased implementation roadmap and acceptance criteria
- [x] Initial data pipeline contract
- [ ] Reusable ingestion, cleaning, and validation modules
- [ ] MySQL schema and repeatable loading process
- [ ] Reusable revenue, retention, RFM, and cancellation analytics
- [ ] Customer churn and lifetime value models
- [ ] Revenue forecasting
- [ ] Streamlit dashboard
- [ ] Automated tests and deployment

## Analytical definitions

Business metrics must state their transaction scope. In particular, distinguish regular sales, cancellations, bad-debt records, other adjustments, and net recorded revenue. Do not treat cancellation records as fraud or assume they map to a specific original purchase unless a documented reconciliation method supports that conclusion.

Customer retention, churn labels, and model features must use explicit observation windows and avoid future-data leakage.

## Development principles

1. Keep notebooks focused on exploration and communication.
2. Put reusable logic in importable modules under `src/`.
3. Validate data before loading it into analytical storage.
4. Keep configuration and secrets outside source code.
5. Make transformations deterministic and testable.
6. Record assumptions and business definitions alongside results.
