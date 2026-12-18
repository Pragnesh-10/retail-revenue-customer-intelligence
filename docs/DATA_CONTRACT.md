# Data Pipeline Contract

This document defines the initial input/output contract for the retail data pipeline. It is a working contract: any change to source columns, cleaning rules, or transaction classifications must be documented and covered by tests.

## 1. Input sources

Supported input formats:
- Online Retail II Excel workbook.
- Prepared CSV exported from the existing cleaning workflow.

The pipeline must never modify the source file. It must record the source filename, processing timestamp, and input row count.

## 2. Expected source fields

| Field | Expected type | Required | Notes |
|---|---|---:|---|
| Invoice | string | Yes | Preserve invoice identifiers as strings. |
| StockCode | string | Yes | Preserve leading zeros and non-numeric codes. |
| Description | string | No | Missing descriptions remain missing unless recovered by a documented rule. |
| Quantity | numeric | Yes | Preserve signed values. |
| InvoiceDate | datetime | Yes | Parse consistently and reject or report unparseable values. |
| Price | numeric | Yes | Preserve signed values. |
| Customer ID | nullable identifier | No | Never invent an ID for missing customers. |
| Country | string | No | Preserve source value; normalize only with a documented mapping. |

The pipeline must validate required columns before performing transformations. It must not rely on physical CSV column order.

## 3. Derived fields

| Field | Definition |
|---|---|
| Revenue | Signed line value calculated as Quantity multiplied by Price. |
| Is_Cancelled | Boolean flag derived from the documented cancellation invoice convention. |
| Is_Bad_Debt | Boolean flag derived from the documented bad-debt record convention. |
| Transaction_Type | Mutually exclusive transaction class assigned using the precedence below. |

Revenue is a signed line value. It must not be described as sales revenue or net revenue without stating which transaction classes are included.

## 4. Initial transaction classification precedence

Apply the first matching rule:

1. Bad Debt: record matches the source's bad-debt marker.
2. Cancellation: invoice identifier matches the source cancellation convention.
3. Negative Quantity: quantity is less than zero.
4. Negative Price: price is less than zero and no earlier rule matched.
5. Regular Transaction: all other valid rows.

This precedence is a proposed explicit policy based on the current project logic. Before release, profile overlaps between these conditions and confirm the policy against actual source records. If a source-specific adjustment class is identified, add it explicitly rather than silently treating it as a regular sale.

Zero quantity and zero price must be separately flagged by validation. Do not automatically discard them without a documented business rule.

## 5. Duplicate policy

- Report exact duplicate rows.
- Report repeated invoice/product/customer combinations for investigation.
- Do not delete rows solely because they share an invoice, product, customer, timestamp, or quantity.
- Any removal rule must include its rationale, affected row count, and an audit trail.

## 6. Missing-value policy

- Missing customer IDs are allowed at transaction level and remain null.
- Missing descriptions remain null unless a StockCode has exactly one unambiguous description in the source data and the recovery rule is documented.
- Missing required identifiers, dates, quantities, or prices must be reported and handled by an explicit reject/quarantine policy.

## 7. Output schema

The processed dataset must expose these columns in a stable, documented schema:

    Invoice
    StockCode
    Description
    Quantity
    InvoiceDate
    Price
    Customer ID
    Country
    Revenue
    Is_Cancelled
    Is_Bad_Debt
    Transaction_Type

Additional audit columns are permitted, but must be documented. Downstream SQL loading must use named column mappings, not assumptions about CSV column position.

## 8. Validation report

Every pipeline run must produce a report with at least:

- Source file and processing timestamp.
- Input and output row counts.
- Missing-value counts for each field.
- Exact duplicate count.
- Invalid or unparseable date count.
- Zero-quantity and zero-price counts.
- Negative-quantity and negative-price counts.
- Transaction counts by Transaction_Type.
- Null customer-ID count.
- Revenue reconciliation: row-level signed revenue sum, with transaction-type breakdown.

A failed required-column check or invalid schema must stop the pipeline with a clear error. Other quality issues must be reported and handled according to an explicit severity policy.

## 9. Reproducibility and acceptance criteria

The pipeline implementation is accepted when:

- The same source and configuration produce the same processed records and validation counts.
- Source data remains unchanged.
- Column types and names are stable.
- Classification rules are deterministic and covered by unit tests, including overlapping conditions.
- Output files are written to the processed-data directory, never over the raw input.
- Logs and validation results make data exclusions and transformations auditable.

## 10. Open decisions before production use

These decisions require profiling the actual dataset and reconciling with existing notebook outputs:

- Whether Negative Price is a distinct business transaction type or a data-quality exception.
- How zero quantity and zero price records should be retained or quarantined.
- Whether the source workbook sheets contain exact duplicates and whether any have a defensible removal rule.
- Which timezone convention should be used for timestamps.
- Whether the processed output should retain source sheet/year metadata.
