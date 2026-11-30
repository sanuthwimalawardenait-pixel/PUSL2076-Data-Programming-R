# RFM calculation notes

**Project:** PUSL2076 Data Programming in R  
**Owner:** Member 2 — RFM feature engineering

## Input and reference date

The RFM table is calculated from the cleaned retail transactions file supplied by Member 1. The supplied file contains 386,252 transaction rows and 9 columns, including 4,333 unique customers. Its latest transaction date is 9 December 2011, so the reference date is 10 December 2011 (one day after the final transaction).

## Measures

- **CustomerID:** the customer identifier used to group transactions.
- **Recency:** days between the reference date and the customer's latest purchase date.
- **Frequency:** number of distinct invoices for the customer. Product rows within one invoice count once.
- **Monetary:** sum of the supplied `Total` values for the customer. The source does not specify a currency, so the values are described in dataset units.

## Output and checks

The script writes `data/customer_rfm.csv`, with one row per customer and columns `CustomerID`, `Recency`, `Frequency`, and `Monetary`. In the supplied run, the output contained 4,333 customers, with no missing RFM values, negative recency values, or duplicate customer IDs. The cleaned input had no missing values, negative quantities, or negative totals; no rows were excluded during the original calculation.

Run `scripts/02_rfm_analysis.R` to regenerate the output. It checks required columns and prevents missing or duplicate customer rows in the saved result. The generated CSV is the handover input for Member 4's K-means analysis.