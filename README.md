# PUSL2076 Data Programming in R

A group project analysing the online retail transactions dataset through sales visualisation, customer RFM features, K-means segmentation, and Apriori association rules.

## Project layout

- `scripts/` contains the numbered analysis scripts.
- `data/` contains the prepared retail ZIP and the RFM handover table.
- `outputs/Member3_Final_Output/` contains the reproducible Member 3 charts and ranked tables.
- `outputs/Member4_Final_Output/` contains the K-means results.
- `outputs/Member5_Apriori_Final_Output/` contains the Apriori results and report.
- `docs/` contains method notes and a short visualization summary.

## Data setup

To use the prepared dataset, download [`data/retail_cleaned.zip`](data/retail_cleaned.zip) from GitHub and extract `retail_cleaned.csv` into the project’s `data/` folder. The analysis scripts expect `data/retail_cleaned.csv`.

To regenerate the CSV, place the raw workbook at `data/Online Retail_.xlsx`. From the project root, run `Rscript scripts/01_data_cleaning.R` with `dplyr` and `readxl` installed. The script writes `data/retail_cleaned.csv`. The raw workbook stays local.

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

Install the packages for the stages you plan to run. To install all of them in R:

```r
install.packages(c(
  "readr", "readxl", "dplyr", "lubridate", "ggplot2", "scales",
  "cluster", "factoextra", "arules", "arulesViz"
))
```

## Run order

Open the RStudio project or run these scripts from the repository root.

| Script | Input | Result |
| --- | --- | --- |
| [01 Data cleaning](scripts/01_data_cleaning.R) | Raw Excel workbook | `data/retail_cleaned.csv` |
| [02 RFM analysis](scripts/02_rfm_analysis.R) | Cleaned CSV | `data/customer_rfm.csv` |
| [03 Visualisation](scripts/03_visualisation.R) | Cleaned CSV | [Member 3 charts and tables](outputs/Member3_Final_Output/) |
| [04 K-means](scripts/04_kmeans.R) | Customer RFM CSV | [Member 4 cluster results](outputs/Member4_Final_Output/) |
| [05 Apriori](scripts/05_apriori.R) | Cleaned CSV or packaged ZIP | [Member 5 rules and charts](outputs/Member5_Apriori_Final_Output/) |

Skip step 01 when using the prepared CSV. Run step 02 before step 04 if you need to regenerate the RFM handover table.
