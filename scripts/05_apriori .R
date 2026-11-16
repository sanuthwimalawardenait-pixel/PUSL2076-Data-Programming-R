# Member 5 - Apriori Market Basket Analysis
# PUSL2076 Data Programming in R
# script: 05_apriori.R

library(arules)
library(arulesViz)
library(dplyr)
library(readr)

# load the cleaned dataset from member 1
retail <- read_csv("retail_cleaned.csv")

head(retail)
str(retail)

# the columns we need are InvoiceNo (transaction id) and Description (product name)
# confirmed with member 1 that these are the right columns

# first check how many invoices and products we have
n_distinct(retail$InvoiceNo)
n_distinct(retail$Description)


# --- data prep ---

# remove rows where invoice or product name is missing
retail <- retail %>%
  filter(!is.na(InvoiceNo), !is.na(Description), Description != "")

# invoices that start with C are cancellations so we remove those
retail <- retail %>%
  filter(!grepl("^C", as.character(InvoiceNo)))

# also remove rows where quantity is negative (returns)
retail <- retail %>%
  filter(Quantity > 0)

# if same product shows up more than once in the same invoice we just keep one
# because for basket analysis we only care if the product was bought not how many
retail <- retail %>%
  distinct(InvoiceNo, Description)

nrow(retail)
n_distinct(retail$InvoiceNo)


# --- build transaction baskets ---

# group products by invoice number
basket_list <- retail %>%
  group_by(InvoiceNo) %>%
  summarise(items = list(Description)) %>%
  pull(items)

# convert to transactions format for arules
transactions <- as(basket_list, "transactions")

summary(transactions)

# quick look at which items appear most often
itemFrequencyPlot(transactions, topN = 20, type = "absolute",
                  main = "Top 20 most purchased products",
                  col = "steelblue")


# --- run apriori ---

# support = 0.01 means the combination must appear in at least 1% of transactions
# confidence = 0.3 means when the left side is bought the right side is bought 30% of the time
# these settings feel reasonable for this dataset since it has a lot of transactions
# too high and we get almost no rules, too low and we get thousands of useless ones

rules <- apriori(transactions,
                 parameter = list(support = 0.01,
                                  confidence = 0.3,
                                  minlen = 2))

length(rules)
summary(rules)


# --- review the rules ---

# sort by lift so we see the strongest associations first
# lift above 1 means the products appear together more than by chance
rules_sorted <- sort(rules, by = "lift", decreasing = TRUE)

inspect(head(rules_sorted, 20))

# remove redundant rules (simpler versions of stronger rules)
rules_pruned <- rules_sorted[!is.redundant(rules_sorted)]

# only keep rules where lift > 1 (actual positive association)
rules_final <- subset(rules_pruned, lift > 1)

length(rules_final)
inspect(head(rules_final, 15))


# --- save the results ---

rules_df <- as(rules_final, "data.frame")

rules_df$support    <- round(rules_df$support, 4)
rules_df$confidence <- round(rules_df$confidence, 4)
rules_df$lift       <- round(rules_df$lift, 4)

# create outputs folder if it doesn't exist
if (!dir.exists("outputs")) dir.create("outputs")

write_csv(rules_df, "outputs/association_rules.csv")


# --- visualisations ---

# scatter plot of support vs confidence, colour shows lift
plot(rules_final, measure = c("support", "confidence"),
     shading = "lift",
     main = "Rules - support vs confidence")

# graph of top 20 rules, shows which products cluster together
plot(head(rules_final, 20), method = "graph", engine = "htmlwidget")

# grouped matrix for top 30 rules
plot(head(rules_final, 30), method = "grouped")


# --- what the rules mean ---

# support = how common the combination is across all transactions
# confidence = given the left side was bought, how often is the right side also bought
# lift = how much more likely the combo is compared to random chance
#        a lift of 3 means 3x more likely than if people picked items independently

# for example a rule like:
# {product A} => {product B}  support=0.02, confidence=0.45, lift=3.1
# means 2% of all invoices contain both, and when A is bought B is bought 45% of the time
# the lift of 3.1 tells us this is a strong genuine association not just coincidence

# these rules could help with things like:
# - putting related products close together in the store
# - creating product bundles or promotions
# - recommending products on a website


# --- limitations ---

# association is not causation, we can only say what happened not why
# products that are bought rarely wont show up because they fall below minimum support
# the data is from one specific time period so seasonal trends might affect some rules
# results apply to this customer base and may not generalise to other stores
