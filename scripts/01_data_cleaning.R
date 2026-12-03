# Load tidyverse and readxl 
library(tidyverse)
library(readxl)

# Load the data (exel file) and check the data before cleaning.
raw <- read_excel(file.path("data", "Online Retail_.xlsx"))
view(raw)
summary(raw)
names(raw)
glimpse(raw)

# Store quantities as whole numbers  and customer IDs asa text
raw$Quantity <- as.integer(raw$Quantity)
raw$CustomerID <- as.character(raw$CustomerID)
class(raw$CustomerID)
class(raw$Quantity)

# Count missing values overall and by column.
sum(is.na(raw))
colSums(is.na(raw))
clean <- raw
view(clean)
view(raw)

# Use the invoice number  for find  missing customer IDs
needs_c_id <- is.na(clean$CustomerID) & !is.na(clean$InvoiceNo)
clean$CustomerID[needs_c_id] <- paste0("UNKNOWN_", clean$InvoiceNo[needs_c_id])
head(clean[needs_c_id, c("InvoiceNo", "CustomerID")])


# Recheck missing values and look at exact duplicate rows
colSums(is.na(clean))
sum(duplicated(clean))
head(clean[duplicated(clean), ])

# Inspect rows with the same invoice number, stock code, and invoice date
same_rows <- group_by(clean, InvoiceNo, StockCode, InvoiceDate)
same_rows <- filter(same_rows, n() > 1)
same_rows <- ungroup(same_rows)
same_rows <- arrange(same_rows, InvoiceNo, StockCode, InvoiceDate)

View(same_rows)

clean_duplicates <- distinct(clean, InvoiceNo, StockCode, InvoiceDate, .keep_all = TRUE)

View(clean_duplicates)
nrow(clean) - nrow(clean_duplicates)

unique(clean$Description)
unique(clean$StockCode)

# Exclude the stock codes listed below and count the rows removed
remove_codes <- c(
  "POST", "DOT", "M", "m", "C2", "23444",
  "D", "S", "BANK CHARGES", "AMAZONFEE", "CRUK", "B")

product_data <- filter(clean_duplicates, !(StockCode %in% remove_codes))
view(product_data)
nrow(clean_duplicates) - nrow(product_data)

# Find descriptions that are linked to exactly one stock code
description_lookup <- filter(product_data, !is.na(Description))
description_lookup <- distinct(description_lookup, Description, StockCode)
description_lookup <- group_by(description_lookup, Description)
description_lookup <- filter(description_lookup, n() == 1)
description_lookup <- ungroup(description_lookup)

View(description_lookup)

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

# Keep purchases with a known customer a positive quantity and a positive price
# Invoice numbers starting with C are cancellations, so exclude them
purchases <- filter(
  product_data_filled,
  !is.na(CustomerID),
  !startsWith(CustomerID, "UNKNOWN_"),
  !startsWith(InvoiceNo, "C"),
  Quantity > 0,
  UnitPrice > 0)

nrow(purchases)
View(purchases)

# Calculate the total for each invoice line.
purchases$Total <- purchases$UnitPrice * purchases$Quantity
View(purchases)

colSums(is.na(purchases))
class(purchases$Total)

# Look at the 100 rows with the largest quantities.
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
final_cleaned<- purchases
view(final_cleaned)
write.csv(final_cleaned, file.path("data", "retail_cleaned.csv"), row.names = FALSE)
# Show the folder where the CSV was saved
getwd()
