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
├── config/
│   └── config.yaml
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
- Retained customers purchased a wider variety of products.
- Frequency and monetary value showed strong positive correlation.

These findings indicate associations between purchasing behaviour and churn. They should not be interpreted as evidence of causation.

### 8. Train-Test Strategy

A temporal split was used to evaluate the models on later customer snapshots.

The split was designed to preserve chronological order and reduce overlap between training and evaluation prediction windows.

| Dataset | Snapshot period |
|---|---|
| Training | June 2010 to March 2011 |
| Purge period | April 2011 to May 2011 |
| Testing | June 2011 to August 2011 |

The training dataset contained 31,309 customer snapshots.

The test dataset contained 8,267 customer snapshots.

The same customer can appear in different periods. Therefore, the evaluation measures performance on future customer snapshots, not generalisation to entirely unseen customers.

### 9. Model Development

Three classification algorithms were explored:

- Logistic Regression
- Decision Tree
- Random Forest

The models were evaluated using:

- Accuracy
- Precision
- Recall
- F1-score
- ROC-AUC
- PR-AUC

PR-AUC was included because churn prediction is a classification problem where precision and recall are important for identifying at-risk customers.

#### Model comparison

| Model | Accuracy | Precision | Recall | F1-score | ROC-AUC | PR-AUC |
|---|---:|---:|---:|---:|---:|---:|
| Logistic Regression | 0.6707 | 0.6045 | 0.7309 | 0.6617 | 0.7452 | 0.6755 |
| Decision Tree | 0.6566 | 0.5746 | 0.8495 | 0.6855 | 0.7509 | 0.6536 |
| Random Forest | 0.6659 | 0.5830 | 0.8487 | 0.6912 | 0.7562 | 0.6786 |

The Random Forest achieved the highest F1-score, ROC-AUC, and PR-AUC among these reported baseline results.

It was selected for further feature evaluation and threshold analysis.

### 10. Feature Selection

Feature importance and feature-set comparisons were used to investigate whether all engineered features contributed useful predictive information.

The final candidate feature set contains six features:

- `Recency_Days`
- `Frequency`
- `Monetary`
- `Product_Diversity`
- `Average_Order_Value`
- `Tenure_Days`

`Total_Quantity` was excluded from this candidate because its removal produced nearly unchanged validation ROC-AUC and PR-AUC.

The six-feature model was evaluated on the temporal test dataset.

**Important:** Feature importance reflects model behaviour. It does not establish causal relationships between customer characteristics and churn.

### 11. Threshold Analysis

A classification threshold determines how many customers are flagged as potentially at risk.

A lower threshold generally increases recall but also increases the number of false positives.

A higher threshold generally reduces the number of customers targeted but risks missing more churners.

Threshold selection was explored using validation data, with F1-score used as one selection criterion.

A threshold of 0.30 was examined as a high-recall operating point for the six-feature Random Forest.

#### Six-feature model at threshold 0.30

| Metric | Result |
|---|---:|
| Accuracy | 0.5876 |
| Precision | 0.5172 |
| Recall | 0.9635 |
| F1-score | 0.6731 |
| ROC-AUC | 0.7546 |
| PR-AUC | 0.6798 |

Confusion matrix:

| | Predicted Retained | Predicted Churned |
|---|---:|---:|
| Actual Retained | 1,349 | 3,276 |
| Actual Churned | 133 | 3,509 |

At this threshold, the model identifies a large proportion of churned customer snapshots, but it also flags many retained customers.

The threshold is therefore a high-recall operating point, not automatically the best business decision.

The test results were explored during model and threshold analysis. They should be treated as exploratory temporal evaluation rather than a completely untouched final holdout.

## Business Impact Analysis

A simplified business impact analysis was conducted to understand how churn predictions might support retention campaigns.

The analysis used illustrative assumptions:

| Assumption | Value |
|---|---:|
| Contact cost per customer | ₹20 |
| Incremental profit per saved customer | ₹500 |
| Campaign success rate among correctly identified churners | 20% |

Under these assumptions, the threshold 0.30 evaluation produced:

| Measure | Estimated result |
|---|---:|
| Customers targeted | 6,789 |
| Correctly identified churners | 3,515 |
| Expected saved customers | 703 |
| Campaign cost | ₹135,780 |
| Expected incremental profit | ₹351,500 |
| Estimated net benefit | ₹215,720 |

These estimates are hypothetical. They are not measured campaign outcomes.

The model predicts churn risk. It does not establish which customers will respond to a retention campaign. A controlled experiment or uplift modelling approach would be needed to estimate the actual causal effect of retention interventions.

## Key Findings

1. Customer purchasing frequency and monetary value are important indicators associated with churn.
2. Recency is useful for distinguishing customers with different levels of recent activity.
3. Cancellation adjustment changes the measurement of retained purchase quantities and revenue.
4. Random Forest performed better than the reported Logistic Regression and Decision Tree baselines on F1-score and ranking metrics.
5. Classification threshold selection has a substantial effect on customer targeting volume.
6. A high-recall strategy identifies more potential churners but also increases false-positive targeting.
7. Business profitability depends on campaign cost, customer value, and actual intervention success.

## Technology Stack

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- Scikit-learn
- Jupyter Notebook
- SQL

The exact installed package versions and dependencies are documented in `requirements.txt`.

## How to Run the Project

### 1. Clone the repository

```bash
git clone https://github.com/Pragnesh-10/retail-revenue-customer-intelligence.git
```

### 2. Navigate to the project directory

```bash
cd retail-revenue-customer-intelligence
```

### 3. Create a virtual environment

```bash
python -m venv venv
```

Activate it:

Windows:

```bash
venv\Scripts\activate
```

macOS/Linux:

```bash
source venv/bin/activate
```

### 4. Install dependencies

```bash
pip install -r requirements.txt
```

### 5. Download the dataset

Download Online Retail II from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii).

Place the dataset in the location expected by the notebooks, or update the notebook's data-loading path.

### 6. Run the notebooks

Open Jupyter Notebook:

```bash
jupyter notebook
```

Recommended order:

1. `data_understanding.ipynb`
2. `data_quality.ipynb`
3. `data_cleaning.ipynb`
4. `EDA.ipynb`
5. `churn_predection.ipynb`

Some notebooks may require their input data or intermediate outputs from earlier steps.

## Conclusion

This project demonstrates an end-to-end analytical approach to retail customer intelligence.

It combines transaction-level data cleaning, cancellation adjustment, customer-level feature engineering, temporal churn labelling, exploratory data analysis, machine learning, and business impact estimation.

The main objective is to translate historical transaction data into useful customer insights and demonstrate how predictive modelling might support customer retention decisions.

The results also highlight the importance of data quality, temporal validation, threshold selection, and clearly documented business assumptions when developing machine learning solutions.