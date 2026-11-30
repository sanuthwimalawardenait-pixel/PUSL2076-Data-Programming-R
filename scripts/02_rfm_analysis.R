# Member 2: customer-level RFM feature engineering
# Run from the repository root.

required_packages <- c("readr", "dplyr")

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0) {
  stop("Install these R packages once, then rerun: ",
       paste(missing_packages, collapse = ", "))
}

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

csv_override <- Sys.getenv("RETAIL_CSV", unset = "")

candidates <- c(
  csv_override,
  "data/retail_cleaned.csv",
  "retail_cleaned.csv"
)

candidates <- candidates[nzchar(candidates) & file.exists(candidates)]

if (length(candidates) == 0) {
  stop("Could not find retail_cleaned.csv. Set RETAIL_CSV to its full path or place it in data/.")
}

retail <- read_csv(candidates[1], show_col_types = FALSE)

required_columns <- c("CustomerID", "InvoiceNo", "InvoiceDate", "Total")

missing_columns <- setdiff(required_columns, names(retail))

if (length(missing_columns) > 0) {
  stop("Required columns are missing: ",
       paste(missing_columns, collapse = ", "))
}

retail <- retail %>%
  filter(!is.na(CustomerID), !is.na(InvoiceNo),
         !is.na(InvoiceDate), !is.na(Total)) %>%
  mutate(
    CustomerID = as.character(CustomerID),
    InvoiceNo = as.character(InvoiceNo),
    InvoiceDate = as.Date(InvoiceDate),
    Total = as.numeric(Total)
  ) %>%
  filter(!is.na(InvoiceDate), !is.na(Total))

if (nrow(retail) == 0) {
  stop("No usable transaction rows remain after required-field checks.")
}

reference_date <- max(retail$InvoiceDate) + 1

customer_rfm <- retail %>%
  group_by(CustomerID) %>%
  summarise(
    Recency = as.integer(reference_date - max(InvoiceDate)),
    Frequency = n_distinct(InvoiceNo),
    Monetary = sum(Total),
    .groups = "drop"
  ) %>%
  select(CustomerID, Recency, Frequency, Monetary) %>%
  arrange(CustomerID)

if (anyNA(customer_rfm) || anyDuplicated(customer_rfm$CustomerID)) {
  stop("RFM output contains missing values or duplicate CustomerID values.")
}

dir.create("data", showWarnings = FALSE, recursive = TRUE)

write_csv(customer_rfm, file.path("data", "customer_rfm.csv"))

cat("Input:", candidates[1], "\n")
cat("Reference date:", format(reference_date, "%d %B %Y"), "\n")
cat("Transaction rows used:", nrow(retail), "\n")
cat("Customers in RFM output:", nrow(customer_rfm), "\n")
cat("Saved:", file.path("data", "customer_rfm.csv"), "\n")

print(summary(customer_rfm[, c("Recency", "Frequency", "Monetary")]))