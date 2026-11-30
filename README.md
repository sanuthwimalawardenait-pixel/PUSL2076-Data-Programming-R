# PUSL2076 Data Programming in R

A group project analysing the online retail transactions dataset through sales visualisation, customer RFM features, K-means segmentation, and Apriori association rules.

## Project layout

- `scripts/` contains the numbered analysis scripts.
- `data/` contains the RFM handover table.
- `outputs/Member3_Final_Output/` contains the reproducible Member 3 charts and ranked tables.
- `outputs/Member4_Final_Output/` contains the K-means results.
- `outputs/Member5_Apriori_Final_Output/` contains the Apriori results and report.
- `docs/` contains method notes and a short visualization summary.

## Data setup

Obtain `retail_cleaned.csv` from the project team and put it in `data/`. The source dataset is kept locally and is not committed to Git.

## Member 2 - RFM Feature Engineering

### Running the RFM Analysis

1. Open the project in RStudio.
2. Make sure `retail_cleaned.csv` is available inside the `data/` folder.
3. Install the required packages once:

```r
install.packages(c("readr", "dplyr"))
```

4. Run the RFM script from the repository root:

```r
source("scripts/02_rfm_analysis.R")
```

5. The generated customer-level RFM output will be saved to:

`data/customer_rfm.csv`

The output contains one record per customer with Recency, Frequency, and Monetary values.


## Requirements

Install the required R packages before running the scripts.

## Run order

Run each script from the repository root in RStudio or with Rscript:

1. `scripts/02_rfm_analysis.R`
2. `scripts/03_visualisation.R`
3. `scripts/04_kmeans.R`
4. `scripts/05_apriori.R`