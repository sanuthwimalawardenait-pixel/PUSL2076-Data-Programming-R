# Member 5: Apriori market basket analysis

suppressPackageStartupMessages({
  library(arules)
  library(arulesViz)
  library(dplyr)
  library(readr)
  library(ggplot2)
})

# Locate the cleaned data file in the project folder or ZIP archive.
csv_override <- Sys.getenv("RETAIL_CSV", unset = "")
zip_override <- Sys.getenv("RETAIL_ZIP", unset = "")

csv_candidates <- c(csv_override, "data/retail_cleaned.csv", "retail_cleaned.csv",
                    "retail_project/retail_cleaned.csv")
csv_candidates <- csv_candidates[nzchar(csv_candidates)]
existing_csv <- csv_candidates[file.exists(csv_candidates)]

if (length(existing_csv) > 0) {
  csv_path <- existing_csv[1]
  retail <- read_csv(csv_path, show_col_types = FALSE)
  message("Reading cleaned data from: ", csv_path)
} else {
  zip_candidates <- c(zip_override, "data/retail_cleaned.zip",
                      "retail_project.zip.zip", "../retail_project.zip.zip")
  zip_candidates <- zip_candidates[nzchar(zip_candidates)]
  existing_zip <- zip_candidates[file.exists(zip_candidates)]
  if (length(existing_zip) == 0) {
    stop("Could not find the cleaned data. See data/README.md or set RETAIL_CSV or RETAIL_ZIP.")
  }
  zip_path <- existing_zip[1]
  zip_entries <- unzip(zip_path, list = TRUE)$Name
  matching_csv <- zip_entries[grepl("(^|/)retail_cleaned\\.csv$", zip_entries)]
  if (length(matching_csv) == 0) stop("The ZIP archive does not contain retail_cleaned.csv.")
  csv_entry <- matching_csv[1]
  csv_connection <- unz(zip_path, csv_entry, open = "rb")
  retail <- tryCatch(
    read_csv(csv_connection, show_col_types = FALSE),
    finally = close(csv_connection)
  )
  message("Reading cleaned data from: ", zip_path, " :: ", csv_entry)
}

required_columns <- c("InvoiceNo", "Description", "Quantity")
missing_columns <- setdiff(required_columns, names(retail))
if (length(missing_columns)) {
  stop("Required columns are missing: ", paste(missing_columns, collapse = ", "))
}

# Remove incomplete records, cancellation invoices, and non-positive quantities.
# Keep one record for each invoice-product pair to form presence-based baskets.
retail_clean <- retail %>%
  filter(!is.na(InvoiceNo), !is.na(Description), !is.na(Quantity)) %>%
  mutate(InvoiceNo = trimws(as.character(InvoiceNo)),
         Description = trimws(as.character(Description))) %>%
  filter(InvoiceNo != "", Description != "", !grepl("^C", InvoiceNo), Quantity > 0) %>%
  distinct(InvoiceNo, Description)

if (nrow(retail_clean) == 0) stop("No invoice-product records remain after cleaning.")

# Group product descriptions by invoice so each invoice becomes one basket.
basket_list <- split(retail_clean$Description, retail_clean$InvoiceNo)
transactions <- as(basket_list, "transactions")
message("Transactions: ", length(transactions),
        " | distinct products: ", length(itemLabels(transactions)))

# Minimum support and confidence values used to find association rules.
min_support <- 0.01
min_confidence <- 0.30
min_length <- 2L

# Save analysis results and visualisations in the outputs folder.
output_dir <- file.path("outputs", "Member5_Apriori_Final_Output")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

png(file.path(output_dir, "member5_item_frequency.png"), width = 1400, height = 900, res = 150)
itemFrequencyPlot(transactions, topN = 20, type = "absolute",
                  main = "20 Most Frequent Products")
dev.off()

rules <- apriori(transactions,
                 parameter = list(supp = min_support, conf = min_confidence,
                                  minlen = min_length, target = "rules"))
rules <- sort(rules, by = "lift", decreasing = TRUE)
rules <- rules[!is.redundant(rules)]
rules <- rules[quality(rules)$lift > 1]

if (length(rules) == 0) {
  warning("No non-redundant rules with lift greater than 1 were found at these thresholds.")
} else {
  rules_table <- as(rules, "data.frame") %>%
    mutate(support = round(support, 4),
           confidence = round(confidence, 4),
           lift = round(lift, 4)) %>%
    arrange(desc(lift))
  write_csv(rules_table, file.path(output_dir, "member5_association_rules.csv"))

  top_rules <- head(rules, 20)
  png(file.path(output_dir, "member5_rules_scatter.png"), width = 1400, height = 1000, res = 150)
  print(plot(top_rules, method = "scatterplot", measure = c("support", "confidence"),
             shading = "lift") + ggtitle("Top Association Rules by Lift"))
  dev.off()

  top_rules_plot <- head(rules_table, 6) %>%
    mutate(rule_label = vapply(rules, function(rule) {
      paste(strwrap(rule, width = 54), collapse = "\n")
    }, character(1)),
    label_x = max(lift) * 1.05,
    rule_label = factor(rule_label, levels = rev(unique(rule_label))))

  max_plot_lift <- max(top_rules_plot$lift)
  png(file.path(output_dir, "member5_top_rules_by_lift.png"), width = 2600, height = 2000, res = 220)
  print(ggplot(top_rules_plot, aes(x = lift, y = rule_label)) +
          geom_col(aes(fill = confidence), width = 0.68) +
          geom_vline(xintercept = 1, linetype = "dashed", color = "grey40") +
          geom_text(aes(x = label_x,
                        label = sprintf("L %.2f  |  C %.1f%%  |  S %.2f%%",
                                        lift, confidence * 100, support * 100)),
                    hjust = 0, size = 4) +
          scale_x_continuous(limits = c(0, max_plot_lift * 2.6), expand = c(0, 0)) +
          scale_fill_gradient(low = "#9ecae1", high = "#d7301f",
                              labels = scales::label_percent(accuracy = 1), guide = "none") +
          labs(title = "Top 6 Association Rules by Lift",
               subtitle = "Bar length shows lift; L = lift, C = confidence, S = support",
               x = "Lift", y = NULL) +
          theme_minimal(base_size = 14) +
          theme(plot.title = element_text(face = "bold"),
                axis.text.y = element_text(size = 11),
                panel.grid.major.y = element_blank(),
                plot.margin = margin(18, 28, 18, 18)))
  dev.off()
}

message("Finished. Results saved in: ", output_dir)
