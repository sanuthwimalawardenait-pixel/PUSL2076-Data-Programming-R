# Member 3 - Retail sales visualisation
# Run from the repository root. Set RETAIL_CSV to the cleaned CSV if it is elsewhere.

required_packages <- c("readr", "dplyr", "lubridate", "ggplot2", "scales")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  stop("Install these R packages once, then rerun: ", paste(missing_packages, collapse = ", "))
}

library(readr)
library(dplyr)
library(lubridate)
library(ggplot2)

csv_override <- Sys.getenv("RETAIL_CSV", unset = "")
csv_candidates <- c(csv_override, "data/retail_cleaned.csv", "retail_cleaned.csv")
csv_candidates <- csv_candidates[nzchar(csv_candidates)]
csv_matches <- csv_candidates[file.exists(csv_candidates)]
if (length(csv_matches) == 0) {
  stop("Could not find retail_cleaned.csv. Set RETAIL_CSV to its full path or place it in data/.")
}

retail <- read_csv(csv_matches[1], show_col_types = FALSE)
required_columns <- c("InvoiceNo", "Description", "InvoiceDate", "Country", "Total")
missing_columns <- setdiff(required_columns, names(retail))
if (length(missing_columns) > 0) {
  stop("Required columns are missing: ", paste(missing_columns, collapse = ", "))
}

retail <- retail %>%
  mutate(
    InvoiceDate = ymd_hms(InvoiceDate),
    Total = as.numeric(Total)
  ) %>%
  filter(!is.na(InvoiceDate), !is.na(Total), !is.na(Description), !is.na(Country))

output_dir <- file.path("outputs", "Member3_Final_Output")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Monthly revenue. The last month may be incomplete if the data ends mid-month.
monthly_sales <- retail %>%
  mutate(YearMonth = floor_date(InvoiceDate, unit = "month")) %>%
  group_by(YearMonth) %>%
  summarise(TotalRevenue = sum(Total), .groups = "drop")

p_monthly <- ggplot(monthly_sales, aes(YearMonth, TotalRevenue)) +
  geom_line(color = "#2878A5", linewidth = 1) +
  geom_point(color = "#174A6E", size = 2) +
  scale_y_continuous(labels = scales::label_comma()) +
  theme_minimal(base_size = 12) +
  labs(
    title = "Monthly revenue",
    subtitle = "Monthly sum of the supplied Total field",
    x = "Month", y = "Revenue (dataset units)",
    caption = "The final month may be partial; check the date range before comparing it with full months."
  )

ggsave(file.path(output_dir, "monthly_sales_trend.png"), p_monthly,
       width = 9, height = 5.5, dpi = 300)

# 2. Ten products with the highest summed transaction Total.
top_products <- retail %>%
  group_by(Description) %>%
  summarise(Revenue = round(sum(Total), 2), .groups = "drop") %>%
  arrange(desc(Revenue)) %>%
  slice_head(n = 10)

p_products <- ggplot(top_products, aes(x = reorder(Description, Revenue), y = Revenue)) +
  geom_col(fill = "#31805A") +
  coord_flip() +
  scale_y_continuous(labels = scales::label_comma()) +
  theme_minimal(base_size = 11) +
  labs(
    title = "Top 10 products by revenue",
    subtitle = "Ranked by the sum of the supplied Total field",
    x = NULL, y = "Revenue (dataset units)",
    caption = "This chart shows the ten highest-revenue products; it does not measure profit."
  )

ggsave(file.path(output_dir, "top_products_revenue.png"), p_products,
       width = 10, height = 6.5, dpi = 300)

# 3. Five highest-revenue markets, excluding the United Kingdom.
top_countries <- retail %>%
  filter(Country != "United Kingdom") %>%
  group_by(Country) %>%
  summarise(Revenue = round(sum(Total), 2), .groups = "drop") %>%
  arrange(desc(Revenue)) %>%
  slice_head(n = 5)

p_countries <- ggplot(top_countries, aes(x = reorder(Country, Revenue), y = Revenue)) +
  geom_col(fill = "#E6784E") +
  coord_flip() +
  scale_y_continuous(labels = scales::label_comma()) +
  theme_minimal(base_size = 12) +
  labs(
    title = "Top 5 international markets",
    subtitle = "United Kingdom excluded; ranked by summed transaction Total",
    x = NULL, y = "Revenue (dataset units)",
    caption = "Only the five highest-revenue international markets are shown."
  )

ggsave(file.path(output_dir, "top_countries_revenue.png"), p_countries,
       width = 9, height = 5.5, dpi = 300)

# 4. Invoice totals below 500 dataset units, excluding zero and negative totals.
order_totals <- retail %>%
  group_by(InvoiceNo) %>%
  summarise(OrderTotal = sum(Total), .groups = "drop") %>%
  filter(OrderTotal > 0, OrderTotal < 500)

p_orders <- ggplot(order_totals, aes(OrderTotal)) +
  geom_histogram(bins = 40, fill = "#8064A2", color = "white") +
  scale_x_continuous(labels = scales::label_comma()) +
  scale_y_continuous(labels = scales::label_comma()) +
  theme_minimal(base_size = 12) +
  labs(
    title = "Distribution of invoice totals below 500",
    subtitle = "Positive invoice totals only",
    x = "Invoice total (dataset units)", y = "Number of invoices",
    caption = "Invoices of 500 or more, and non-positive totals, are excluded from this view."
  )

ggsave(file.path(output_dir, "order_totals_distribution.png"), p_orders,
       width = 9, height = 5.5, dpi = 300)

# Save the ranked tables used to make the product and country charts.
write_csv(top_products, file.path(output_dir, "top_products_revenue.csv"))
write_csv(top_countries, file.path(output_dir, "top_countries_revenue.csv"))

cat("Member 3 charts and tables saved in ", output_dir, "\n", sep = "")
