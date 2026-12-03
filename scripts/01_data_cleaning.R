# Member 1: clean the online retail workbook from the repository root.
suppressPackageStartupMessages({
  library(dplyr)
  library(readxl)
})

input_path <- file.path("data", "Online Retail_.xlsx")
if (!file.exists(input_path)) {
  stop("Place the raw workbook at ", input_path, " before running the cleaning script.")
}

raw <- read_excel(input_path)
required_columns <- c("InvoiceNo", "StockCode", "Description", "Quantity",
                      "InvoiceDate", "UnitPrice", "CustomerID", "Country")
missing_columns <- setdiff(required_columns, names(raw))
if (length(missing_columns)) {
  stop("Required columns are missing: ", paste(missing_columns, collapse = ", "))
}
raw$InvoiceNo <- as.character(raw$InvoiceNo)
raw$StockCode <- as.character(raw$StockCode)
summary(raw)
names(raw)
glimpse(raw)

# Store quantities as integers and customer IDs as text.
raw$Quantity <- as.integer(raw$Quantity)
raw$CustomerID <- as.character(raw$CustomerID)
class(raw$CustomerID)
class(raw$Quantity)

# Count missing values overall and by column.
sum(is.na(raw))
colSums(is.na(raw))
clean <- raw

# Label missing customer IDs by invoice so they can be excluded later.
needs_c_id <- is.na(clean$CustomerID) & !is.na(clean$InvoiceNo)
clean$CustomerID[needs_c_id] <- paste0("UNKNOWN_", clean$InvoiceNo[needs_c_id])
head(clean[needs_c_id, c("InvoiceNo", "CustomerID")])


# Recheck missing values and look at exact duplicate rows
colSums(is.na(clean))
message("Exact duplicate rows before deduplication: ", sum(duplicated(clean)))
head(clean[duplicated(clean), ])

# Inspect rows with the same invoice number, stock code, and invoice date
same_rows <- group_by(clean, InvoiceNo, StockCode, InvoiceDate)
same_rows <- filter(same_rows, n() > 1)
same_rows <- ungroup(same_rows)
same_rows <- arrange(same_rows, InvoiceNo, StockCode, InvoiceDate)


clean_duplicates <- distinct(clean, InvoiceNo, StockCode, InvoiceDate, .keep_all = TRUE)

message("Rows removed by invoice, stock code and date: ", nrow(clean) - nrow(clean_duplicates))

unique(clean$Description)
unique(clean$StockCode)

# Exclude the stock codes listed below and count the rows removed
remove_codes <- c(
  "POST", "DOT", "M", "m", "C2", "23444",
  "D", "S", "BANK CHARGES", "AMAZONFEE", "CRUK", "B")

product_data <- filter(clean_duplicates, !(StockCode %in% remove_codes))
nrow(clean_duplicates) - nrow(product_data)

# Build a lookup for stock codes that have exactly one known description.
stock_lookup  <- filter(product_data, !is.na(Description))
stock_lookup <- distinct(stock_lookup, StockCode, Description)
stock_lookup  <- group_by(stock_lookup, StockCode)
stock_lookup  <-  filter(stock_lookup, n() == 1)
stock_lookup  <- ungroup(stock_lookup)
stock_lookup  <-rename(stock_lookup, KnownDescription = Description)

# Join by stock code and use the lookup to fill missing descriptions.
product_data_filled <- left_join(product_data, stock_lookup, by = "StockCode")
product_data_filled <-  mutate(
  product_data_filled,
  Description = coalesce(Description, KnownDescription))
product_data_filled <- select(product_data_filled, -KnownDescription)

sum(is.na(product_data$Description))
sum(is.na(product_data_filled$Description))

# Keep purchases with known customers, positive quantities and positive prices.
# Invoice numbers starting with C indicate cancellations.
purchases <- filter(
  product_data_filled,
  !is.na(CustomerID),
  !startsWith(CustomerID, "UNKNOWN_"),
  !startsWith(InvoiceNo, "C"),
  Quantity > 0,
  UnitPrice > 0)

nrow(purchases)

# Calculate the total for each invoice line.
purchases$Total <- purchases$UnitPrice * purchases$Quantity

colSums(is.na(purchases))
class(purchases$Total)

# Inspect large quantities before excluding two unusually large purchase lines.
head(purchases[order(purchases$Quantity, decreasing = TRUE), ], 100)
purchases <- purchases[!(
  (purchases$InvoiceNo == "581483" & purchases$StockCode == "23843") |
    (purchases$InvoiceNo == "541431" & purchases$StockCode == "23166")), ]

# Check how many rows still match either excluded invoice line.
sum(
  (purchases$InvoiceNo == "581483" & purchases$StockCode == "23843") |
    (purchases$InvoiceNo == "541431" & purchases$StockCode == "23166")
)

# Save the cleaned data as a CSV
output_path <- file.path("data", "retail_cleaned.csv")
write.csv(purchases, output_path, row.names = FALSE)
message("Saved ", nrow(purchases), " rows to ", output_path)
