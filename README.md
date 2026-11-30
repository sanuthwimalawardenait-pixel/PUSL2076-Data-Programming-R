# PUSL2076 Data Programming in R

A group project analysing the online retail transactions dataset through sales visualisation, customer RFM features, K-means segmentation, and Apriori association rules.

## Project layout

- `scripts/` contains the numbered analysis scripts.
- `data/` contains the small RFM handover table. The large cleaned transaction file is kept locally and is not committed.
- `outputs/Member3_Final_Output/` contains the reproducible Member 3 charts and ranked tables.
- `outputs/Member4_Final_Output/` contains the K-means results.
- `outputs/Member5_Apriori_Final_Output/` contains the Apriori results and report.
- `docs/` contains method notes and a short visualization summary.

## Data setup

Obtain `retail_cleaned.csv` from the project team and put it in `data/`. This source dataset is intentionally excluded from Git because it is large and is not redistributed in this repository. If it is stored elsewhere, set `RETAIL_CSV` to its full path before running a script.

```r
Sys.setenv(RETAIL_CSV = "/full/path/to/retail_cleaned.csv")
```

The data must include the columns required by the script being run. Scripts report missing packages or columns with an error message. Install required packages once in RStudio if prompted; the scripts do not install packages every time they run.

## Run order

Run each script from the repository root in RStudio or with `Rscript`:

1. `scripts/02_rfm_analysis.R` creates `data/customer_rfm.csv`.
2. `scripts/03_visualisation.R` creates Member 3 charts and ranked CSV tables.
3. `scripts/04_kmeans.R` uses the RFM table and writes segmentation results.
4. `scripts/05_apriori.R` uses transaction data and writes association rules and charts.

Members 2–5 are represented in the current repository. The Member 1 cleaned-data preparation script was not included in the files provided for this repository, so the cleaned source CSV must be obtained separately.

## Requirements

R and the packages `readr`, `dplyr`, `lubridate`, `ggplot2`, `scales`, `arules`, `arulesViz`, `factoextra`, and `cluster` are used across the scripts. Install only the packages needed for the analysis you are running.