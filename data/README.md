# Data directory

This directory is reserved for local dataset files. Data files are excluded from version control.

## Expected layout

```text
data/
├── raw/
│   └── online_retail_II.xlsx
└── processed/
    └── online_retail_cleaned.csv
```

The exact source filename can differ. Update the project configuration or ingestion command when it does.

## Data handling rules

- Keep an untouched copy of the source dataset in `raw/`.
- Write cleaned outputs to `processed/`.
- Never overwrite the raw source during cleaning.
- Record row counts and validation results for each processing run.
- Do not commit customer-level datasets, database exports, or credentials.
- Document every exclusion, correction, and transaction-classification rule.

The cleaned CSV should preserve a consistent schema. The current project analysis uses fields such as `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer ID`, `Country`, `Revenue`, `Is_Cancelled`, `Is_Bad_Debt`, and `Transaction_Type`. Confirm the actual exported column order before importing it into MySQL.
