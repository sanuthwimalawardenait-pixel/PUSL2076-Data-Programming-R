library(readr)

retail_cleaned <- read_csv(file.choose())

# Check dataset rows
nrow(retail_cleaned)

# Check dataset columns
ncol(retail_cleaned)

# Display column names
names(retail_cleaned)

colSums(is.na(retail_cleaned))

sum(retail_cleaned$Quantity < 0, na.rm = TRUE)

sum(retail_cleaned$Total < 0, na.rm = TRUE)

range(retail_cleaned$InvoiceDate, na.rm = TRUE)

# Count unique customers
length(unique(retail_cleaned$CustomerID))

# Count unique invoices
length(unique(retail_cleaned$InvoiceNo))

# Check data types
str(retail_cleaned)

# Reference Date
reference_date <- as.Date(max(retail_cleaned$InvoiceDate)) + 1

# Calculate Monetary
monetary <- aggregate(
  Total ~ CustomerID,
  data = retail_cleaned,
  FUN = sum
)

names(monetary)[2] <- "Monetary"


# Calculate Frequency
frequency <- aggregate(
  InvoiceNo ~ CustomerID,
  data = retail_cleaned,
  FUN = function(x) length(unique(x))
)

names(frequency)[2] <- "Frequency"


# Find Latest Purchase Date
latest_purchase <- aggregate(
  InvoiceDate ~ CustomerID,
  data = retail_cleaned,
  FUN = max
)


# Combine RFM data
customer_rfm <- merge(monetary, frequency, by = "CustomerID")

customer_rfm <- merge(
  customer_rfm,
  latest_purchase,
  by = "CustomerID"
)


# Calculate Recency
customer_rfm$Recency <- as.numeric(
  reference_date - as.Date(customer_rfm$InvoiceDate)
)


# Final RFM Table
customer_rfm <- customer_rfm[
  , c("CustomerID", "Recency", "Frequency", "Monetary")
]

# Display first 6 customers
head(customer_rfm)



# Check total customers in RFM table
nrow(customer_rfm)

# Check missing values
colSums(is.na(customer_rfm))

# Check negative Recency
sum(customer_rfm$Recency < 0)

# Check duplicate customers
sum(duplicated(customer_rfm$CustomerID))

# Summary of RFM values
summary(customer_rfm)


# Save RFM table as CSV
write_csv(customer_rfm, "customer_rfm.csv")

# Check saved file location
getwd()



