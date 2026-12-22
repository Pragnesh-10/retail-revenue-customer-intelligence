# Retail Revenue & Customer Intelligence

An end-to-end data analytics and machine learning project using the Online Retail II dataset. This project explores retail transaction data, analyses customer purchasing behaviour, adjusts purchase quantities for cancellations, and develops a model to identify customers at risk of churning.

## Project Overview

Retail businesses need to understand customer behaviour, monitor revenue patterns, and identify customers who are likely to stop purchasing.

This project uses historical retail transactions to answer questions such as:

- How do purchasing patterns differ between retained and churned customers?
- Which customer characteristics are associated with churn?
- How should cancellations be accounted for when calculating customer purchasing activity?
- How accurately can historical customer behaviour predict future churn?
- How might a business use churn predictions to prioritise retention campaigns?

The project follows a data analysis and machine learning workflow, from data understanding and cleaning to feature engineering, model evaluation, and business impact estimation.

## Objectives

1. Understand the structure and quality of retail transaction data.
2. Clean transaction records and prepare merchandise sales data.
3. Analyse revenue and customer purchasing behaviour.
4. Account for cancellations when calculating retained purchase quantities.
5. Build customer-level features using historical transaction data.
6. Define customer churn using a future prediction window.
7. Train and compare classification models.
8. Evaluate model performance using appropriate classification metrics.
9. Explore how prediction thresholds affect customer targeting and estimated campaign economics.

## Dataset

**Dataset:** Online Retail II

The dataset contains historical transactions from a UK-based online retail business.

It includes information such as:

- Invoice number
- Stock code
- Product description
- Quantity purchased
- Invoice date
- Unit price
- Customer ID
- Country

The data contains regular purchases, cancellations, missing customer identifiers, duplicate records, and other transaction irregularities.

**Dataset source:** [UCI Machine Learning Repository, Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

The raw dataset is not included in this repository. Download it from the original source and follow the notebook instructions to load it.

## Repository Structure

```text
retail-revenue-customer-intelligence/
│
├── data_cleaning.ipynb
├── data_quality.ipynb
├── data_understanding.ipynb
├── EDA.ipynb
├── churn_predection.ipynb
│
├── Load_Dataset.sql
├── Untitled.sql
│
├── requirements.txt
├── README.md
└── .gitignore
```

### Notebook descriptions

| File | Purpose |
|---|---|
| `data_understanding.ipynb` | Initial dataset exploration and understanding |
| `data_quality.ipynb` | Data quality checks and identification of inconsistencies |
| `data_cleaning.ipynb` | Transaction cleaning and preparation |
| `EDA.ipynb` | Exploratory analysis of retail transactions and customer behaviour |
| `churn_predection.ipynb` | Cancellation adjustment, customer-level feature engineering, churn labelling, model training, and evaluation |

The SQL files contain database-related scripts associated with the project.

## Methodology

### 1. Data Understanding and Quality Assessment

The initial analysis examined:

- Dataset dimensions and data types
- Missing values
- Duplicate records
- Negative and zero prices
- Negative quantities
- Cancellation transactions
- Missing customer identifiers
- Transaction-level revenue patterns

This step helped identify data quality issues that needed attention before customer-level analysis.

### 2. Data Cleaning

The cleaning process included:

- Handling missing customer identifiers for customer-level analysis.
- Separating purchase and cancellation transactions.
- Excluding non-merchandise stock codes from the final merchandise analysis.
- Removing invalid price records.
- Recalculating transaction revenue using quantity multiplied by unit price.
- Retaining valid merchandise purchase transactions for customer analysis.

The final merchandise analysis excludes the following non-merchandise stock codes:

`DOT`, `POST`, `M`, `D`, `ADJUST`, `TEST002`, `PADS`.

### 3. Cancellation Adjustment

A key part of the project was accounting for cancelled quantities before calculating customer purchasing activity.

Simply removing cancellation invoices would overstate the quantity and revenue retained from purchases.

To address this, I implemented a chronological LIFO (Last In, First Out) allocation approach.

The process:

1. Groups transactions by customer and product.
2. Processes purchases and cancellations chronologically.
3. Matches cancellation quantities against previous purchase quantities.
4. Allocates cancellations to the most recent available purchase lots first.
5. Calculates remaining purchased quantities.
6. Calculates adjusted revenue using the original purchase price for matched quantities.

**Reconciliation results:**

| Measure | Result |
|---|---:|
| Purchase lots | 766,495 |
| Unique customers | 5,853 |
| Total purchased quantity | 10,532,616 |
| Matched cancellation allocations | 16,282 |
| Matched cancellation quantity | 452,112 |
| Remaining quantity | 10,080,504 |
| Unmatched cancellation quantity | 14,044 |

The quantity reconciliation was checked to ensure that purchased quantities were accounted for through matched cancellations and remaining quantities.

**Important assumption:** The dataset does not provide a confirmed direct link between every cancellation and its original purchase line. LIFO is therefore an analytical allocation assumption, not a verified reconstruction of the retailer's actual cancellation process.

### 4. Customer Snapshot Creation

I used a time-based approach to construct customer-level datasets.

Each snapshot contains:

- An observation window of 180 days.
- A prediction window of 90 days.

Monthly snapshots were created from June 2010 through August 2011.

The observation window was used to calculate customer behaviour. The following 90-day period was used to determine the churn label.

This approach helps ensure that future purchasing information does not enter historical customer features.

### 5. Feature Engineering

The following customer-level features were created:

| Feature | Description |
|---|---|
| `Recency_Days` | Days since the customer's most recent purchase |
| `Frequency` | Number of distinct purchase invoices |
| `Monetary` | Adjusted customer revenue |
| `Total_Quantity` | Total remaining purchased quantity |
| `Product_Diversity` | Number of distinct products purchased |
| `Average_Order_Value` | Adjusted monetary value divided by purchase frequency |
| `Tenure_Days` | Days since the customer's earliest qualifying purchase |

These features capture customer activity, purchasing frequency, spending behaviour, product variety, and relationship duration.

### 6. Churn Definition

Churn is defined using future purchasing behaviour.

A customer is labelled as churned if they have no qualifying remaining purchase activity during the 90-day prediction window.

A customer is labelled as retained if they have qualifying remaining purchase activity during that period.

The label calculation accounts for cancellations observed through the end of the prediction window.

This is an operational definition for this project. It does not establish that a customer permanently left the business.

### 7. Exploratory Data Analysis

The EDA examined:

- Customer distribution across churn classes
- Purchasing frequency and monetary behaviour
- Recency and tenure patterns
- Feature distributions and skewness
- Relationships between numerical features
- Differences between retained and churned customers

Some important observations:

- Retained customers had lower average recency than churned customers.
- Retained customers showed higher average purchase frequency.
- Retained customers generated higher average monetary value.
- Retained customers purchased a wider variety