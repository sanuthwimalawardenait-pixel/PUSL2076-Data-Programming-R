
# ============================================================
# PUSL2076 - Data Programming in R
# Member 4 - K-means Customer Segmentation
#
# Input: customer_rfm.csv
# Output: Customer clusters, summary tables and plots
#
# Author: Member 4
# ============================================================


# ------------------------------------------------------------
# 1. Load required packages and import data
# ------------------------------------------------------------

library(dplyr)
library(factoextra)
library(cluster)

# Import customer RFM dataset
rfm_data <- read.csv("customer_rfm.csv")

# Inspect dataset
head(rfm_data)

# Check dimensions
dim(rfm_data)

# Check column names
colnames(rfm_data)

# Check data structure
str(rfm_data)


# ------------------------------------------------------------
# 2. Prepare RFM data for K-means
# ------------------------------------------------------------

# Select numeric RFM variables
rfm_numeric <- rfm_data[, c(
  "Recency",
  "Frequency",
  "Monetary"
)]

# Scale RFM variables
rfm_scaled <- scale(rfm_numeric)

# Inspect scaled data
head(rfm_scaled)

# Check means and standard deviations
colMeans(rfm_scaled)
apply(rfm_scaled, 2, sd)


# ------------------------------------------------------------
# 3. Check data quality
# ------------------------------------------------------------

# Missing values
colSums(is.na(rfm_data))

# Duplicate customer IDs
sum(duplicated(rfm_data$CustomerID))

# Negative values
colSums(rfm_numeric < 0)

# Zero values
colSums(rfm_numeric == 0)

# Summary statistics
summary(rfm_numeric)

# Inspect extreme values
boxplot(
  rfm_numeric,
  main = "RFM Variables - Outlier Inspection",
  col = "lightblue"
)


# ------------------------------------------------------------
# 4. Determine optimal number of clusters - Elbow Method
# ------------------------------------------------------------

set.seed(123)

elbow_plot <- fviz_nbclust(
  rfm_scaled,
  kmeans,
  method = "wss",
  k.max = 10
) +
  labs(
    title = "Elbow Method for Optimal Number of Clusters",
    x = "Number of Clusters (K)",
    y = "Within-Cluster Sum of Squares"
  )

print(elbow_plot)


# ------------------------------------------------------------
# 5. Determine optimal number of clusters - Silhouette Method
# ------------------------------------------------------------

silhouette_plot <- fviz_nbclust(
  rfm_scaled,
  kmeans,
  method = "silhouette",
  k.max = 10
) +
  labs(
    title = "Silhouette Method for Optimal Number of Clusters",
    x = "Number of Clusters (K)",
    y = "Average Silhouette Width"
  )

print(silhouette_plot)


# ------------------------------------------------------------
# 6. Calculate numerical silhouette scores
# ------------------------------------------------------------

# Calculate distance matrix once
rfm_distance <- dist(rfm_scaled)

set.seed(123)

silhouette_scores <- sapply(2:10, function(k) {
  
  km_model <- kmeans(
    rfm_scaled,
    centers = k,
    nstart = 25
  )
  
  sil <- silhouette(
    km_model$cluster,
    rfm_distance
  )
  
  mean(sil[, 3])
})

# Create silhouette results table
silhouette_results <- data.frame(
  K = 2:10,
  Average_Silhouette = silhouette_scores
)

print(silhouette_results)


# ------------------------------------------------------------
# 7. Inspect K = 2 solution
# ------------------------------------------------------------

set.seed(123)

kmeans_2 <- kmeans(
  rfm_scaled,
  centers = 2,
  nstart = 25
)

rfm_k2 <- rfm_data
rfm_k2$Cluster <- kmeans_2$cluster

# Median RFM values
cat("\nK = 2 Cluster Summary\n")

print(aggregate(
  rfm_k2[, c("Recency", "Frequency", "Monetary")],
  by = list(Cluster = rfm_k2$Cluster),
  FUN = median
))

# Customer counts
cat("\nK = 2 Customer Counts\n")
print(table(rfm_k2$Cluster))


# ------------------------------------------------------------
# 8. Inspect K = 3 and K = 4 solutions
# ------------------------------------------------------------

# K = 3
set.seed(123)

kmeans_3 <- kmeans(
  rfm_scaled,
  centers = 3,
  nstart = 25
)

rfm_k3 <- rfm_data
rfm_k3$Cluster <- kmeans_3$cluster

cat("\nK = 3 Cluster Summary\n")

print(aggregate(
  rfm_k3[, c("Recency", "Frequency", "Monetary")],
  by = list(Cluster = rfm_k3$Cluster),
  FUN = median
))

cat("\nK = 3 Customer Counts\n")
print(table(rfm_k3$Cluster))


# K = 4
set.seed(123)

kmeans_4 <- kmeans(
  rfm_scaled,
  centers = 4,
  nstart = 25
)

rfm_k4 <- rfm_data
rfm_k4$Cluster <- kmeans_4$cluster

cat("\nK = 4 Cluster Summary\n")

print(aggregate(
  rfm_k4[, c("Recency", "Frequency", "Monetary")],
  by = list(Cluster = rfm_k4$Cluster),
  FUN = median
))

cat("\nK = 4 Customer Counts\n")
print(table(rfm_k4$Cluster))


# ------------------------------------------------------------
# 9. Compare K = 3 and K = 4 model quality
# ------------------------------------------------------------

model_comparison <- data.frame(
  
  K = c(3, 4),
  
  Total_WSS = c(
    kmeans_3$tot.withinss,
    kmeans_4$tot.withinss
  ),
  
  Between_WSS = c(
    kmeans_3$betweenss,
    kmeans_4$betweenss
  ),
  
  Explained_Variation = c(
    kmeans_3$betweenss / kmeans_3$totss,
    kmeans_4$betweenss / kmeans_4$totss
  )
)

cat("\nModel Comparison Results\n")
print(model_comparison)

# Inspect K = 2 cluster sizes
table(kmeans_2$cluster)

# Inspect K = 2 cluster proportions
prop.table(table(kmeans_2$cluster)) * 100

# Inspect K = 2 silhouette summary
sil_k2 <- silhouette(
  kmeans_2$cluster,
  rfm_distance
)

summary(sil_k2)

# Check the silhouette distribution
table(cut(
  sil_k2[, 3],
  breaks = c(-1, 0, 0.25, 0.5, 0.75, 1)
))

# ------------------------------------------------------------
# Inspect silhouette quality of K = 4
# ------------------------------------------------------------

sil_k4 <- silhouette(
  kmeans_4$cluster,
  rfm_distance
)

# Display silhouette summary
summary(sil_k4)

# Check average silhouette width per cluster
aggregate(
  sil_k4[, 3],
  by = list(Cluster = sil_k4[, 1]),
  FUN = mean
)

# Check silhouette distribution
table(cut(
  sil_k4[, 3],
  breaks = c(-1, 0, 0.25, 0.5, 0.75, 1)
))

# ------------------------------------------------------------
# Inspect silhouette quality of K = 3
# ------------------------------------------------------------

sil_k3 <- silhouette(
  kmeans_3$cluster,
  rfm_distance
)

# Display silhouette summary
summary(sil_k3)

# Check average silhouette width per cluster
aggregate(
  sil_k3[, 3],
  by = list(Cluster = sil_k3[, 1]),
  FUN = mean
)

# Check silhouette distribution
table(cut(
  sil_k3[, 3],
  breaks = c(-1, 0, 0.25, 0.5, 0.75, 1)
))

# ------------------------------------------------------------
# Investigate extreme Monetary values
# ------------------------------------------------------------

# Monetary summary
summary(rfm_data$Monetary)

# Highest 15 Monetary values
head(
  rfm_data[order(-rfm_data$Monetary), ],
  15
)

# Monetary quantiles
quantile(
  rfm_data$Monetary,
  probs = c(0.50, 0.75, 0.90, 0.95, 0.99, 0.995, 1)
)

# Visualise Monetary distribution
boxplot(
  rfm_data$Monetary,
  main = "Monetary Value - Outlier Inspection",
  ylab = "Monetary Value",
  col = "lightblue"
)

# Visualise distribution using log scale
hist(
  log10(rfm_data$Monetary),
  main = "Log-Transformed Monetary Distribution",
  xlab = "Log10(Monetary)",
  col = "lightblue"
)


# ------------------------------------------------------------
# Investigate the effect of extreme Monetary values
# Using log-transformed Monetary values
# ------------------------------------------------------------

# Prepare alternative RFM data
rfm_log <- data.frame(
  Recency = rfm_data$Recency,
  Frequency = rfm_data$Frequency,
  Monetary = log10(rfm_data$Monetary)
)

# Scale the transformed RFM variables
rfm_scaled_log <- scale(rfm_log)

# Check the transformed data
summary(rfm_log)

# Elbow Method
set.seed(123)

fviz_nbclust(
  rfm_scaled_log,
  kmeans,
  method = "wss",
  k.max = 10
) +
  labs(
    title = "Elbow Method - Log-Transformed RFM",
    x = "Number of Clusters (K)",
    y = "Within-Cluster Sum of Squares"
  )

# Silhouette Method
set.seed(123)

fviz_nbclust(
  rfm_scaled_log,
  kmeans,
  method = "silhouette",
  k.max = 10
) +
  labs(
    title = "Silhouette Method - Log-Transformed RFM",
    x = "Number of Clusters (K)",
    y = "Average Silhouette Width"
  )

# Calculate distance matrix
rfm_distance_log <- dist(rfm_scaled_log)

# Compare K = 3 and K = 4
set.seed(123)

kmeans_log_3 <- kmeans(
  rfm_scaled_log,
  centers = 3,
  nstart = 25
)

set.seed(123)

kmeans_log_4 <- kmeans(
  rfm_scaled_log,
  centers = 4,
  nstart = 25
)

# Compare cluster sizes
cat("\nLog-transformed K = 3 Counts\n")
print(table(kmeans_log_3$cluster))

cat("\nLog-transformed K = 4 Counts\n")
print(table(kmeans_log_4$cluster))

# Compare average silhouette widths
sil_log_3 <- silhouette(
  kmeans_log_3$cluster,
  rfm_distance_log
)

sil_log_4 <- silhouette(
  kmeans_log_4$cluster,
  rfm_distance_log
)

cat("\nLog-transformed K = 3 Silhouette\n")
print(summary(sil_log_3))

cat("\nLog-transformed K = 4 Silhouette\n")
print(summary(sil_log_4))


# ------------------------------------------------------------
# Final candidate: Log-transformed K = 3
# Customer profile investigation
# ------------------------------------------------------------

# Add cluster assignments to original customer data
rfm_log_k3 <- rfm_data
rfm_log_k3$Cluster <- kmeans_log_3$cluster

# Customer counts
cat("\nLog K = 3 Customer Counts\n")
print(table(rfm_log_k3$Cluster))

# Customer percentages
cat("\nCustomer Percentages\n")
print(round(
  prop.table(table(rfm_log_k3$Cluster)) * 100,
  2
))

# Median RFM values for each cluster
cat("\nLog K = 3 Cluster Profiles\n")

log_k3_summary <- aggregate(
  rfm_log_k3[, c("Recency", "Frequency", "Monetary")],
  by = list(Cluster = rfm_log_k3$Cluster),
  FUN = median
)

print(log_k3_summary)

# ============================================================
# FINAL OUTPUT GENERATION - MEMBER 4
# Selected Model: Log-transformed K-means (K = 3)
# ============================================================

# Create output folder
dir.create("Member4_Final_Output",
           showWarnings = FALSE)

# ------------------------------------------------------------
# 1. Final customer cluster assignments
# ------------------------------------------------------------

final_customer_segments <- rfm_data

final_customer_segments$Cluster <- kmeans_log_3$cluster

write.csv(
  final_customer_segments,
  "Member4_Final_Output/Final_Customer_Segments.csv",
  row.names = FALSE
)


# ------------------------------------------------------------
# 2. Final cluster profile summary
# ------------------------------------------------------------

final_cluster_profiles <- aggregate(
  final_customer_segments[, c(
    "Recency",
    "Frequency",
    "Monetary"
  )],
  by = list(Cluster = final_customer_segments$Cluster),
  FUN = median
)

print(final_cluster_profiles)

write.csv(
  final_cluster_profiles,
  "Member4_Final_Output/Final_Cluster_Profiles.csv",
  row.names = FALSE
)


# ------------------------------------------------------------
# 3. Final customer counts and percentages
# ------------------------------------------------------------

final_cluster_counts <- as.data.frame(
  table(final_customer_segments$Cluster)
)

colnames(final_cluster_counts) <- c(
  "Cluster",
  "Customer_Count"
)

final_cluster_counts$Percentage <- round(
  final_cluster_counts$Customer_Count /
    sum(final_cluster_counts$Customer_Count) * 100,
  2
)

print(final_cluster_counts)

write.csv(
  final_cluster_counts,
  "Member4_Final_Output/Final_Cluster_Counts.csv",
  row.names = FALSE
)


# ------------------------------------------------------------
# 4. Final model evaluation
# ------------------------------------------------------------

final_model_evaluation <- data.frame(
  Model = c("Log K = 3", "Log K = 4"),
  Average_Silhouette = c(
    mean(sil_log_3[, 3]),
    mean(sil_log_4[, 3])
  )
)

print(final_model_evaluation)

write.csv(
  final_model_evaluation,
  "Member4_Final_Output/Model_Evaluation.csv",
  row.names = FALSE
)


# ------------------------------------------------------------
# 5. Save Elbow Method graph
# ------------------------------------------------------------

png(
  "Member4_Final_Output/Log_Elbow_Plot.png",
  width = 1200,
  height = 800
)

print(
  fviz_nbclust(
    rfm_scaled_log,
    kmeans,
    method = "wss",
    k.max = 10
  ) +
    labs(
      title = "Elbow Method - Log-Transformed RFM",
      x = "Number of Clusters (K)",
      y = "Within-Cluster Sum of Squares"
    )
)

dev.off()


# ------------------------------------------------------------
# 6. Save Silhouette Method graph
# ------------------------------------------------------------

png(
  "Member4_Final_Output/Log_Silhouette_Plot.png",
  width = 1200,
  height = 800
)

print(
  fviz_nbclust(
    rfm_scaled_log,
    kmeans,
    method = "silhouette",
    k.max = 10
  ) +
    labs(
      title = "Silhouette Method - Log-Transformed RFM",
      x = "Number of Clusters (K)",
      y = "Average Silhouette Width"
    )
)

dev.off()


# ------------------------------------------------------------
# 7. Save final customer segmentation graph
# ------------------------------------------------------------

png(
  "Member4_Final_Output/Final_Cluster_Plot.png",
  width = 1200,
  height = 900
)

print(
  fviz_cluster(
    kmeans_log_3,
    data = rfm_scaled_log,
    geom = "point",
    ellipse.type = "norm",
    main = "Final Customer Segmentation - K = 3"
  )
)

dev.off()


# ------------------------------------------------------------
# 8. Save final silhouette graph
# ------------------------------------------------------------

png(
  "Member4_Final_Output/Final_Silhouette_Plot.png",
  width = 1200,
  height = 900
)

print(fviz_silhouette(sil_log_3))

dev.off()


# ------------------------------------------------------------
# 9. Completion message
# ------------------------------------------------------------

cat("\n====================================\n")
cat("MEMBER 4 OUTPUT GENERATION COMPLETED\n")
cat("====================================\n")

cat("\nAll final files saved in:\n")
cat("Member4_Final_Output\n")

exists("rfm_data")
exists("rfm_scaled")
exists("rfm_distance")
exists("kmeans_3")
exists("kmeans_4")

exists("rfm_scaled_log")
exists("rfm_distance_log")
exists("kmeans_log_3")
exists("kmeans_log_4")
exists("sil_log_3")
exists("sil_log_4")

list.files("Member4_Final_Output")

final_cluster_profiles
final_cluster_counts
final_model_evaluation

write.csv(
  silhouette_results,
  "Member4_Final_Output/Silhouette_Results.csv",
  row.names = FALSE
)
file.exists("Member4_Final_Output/Silhouette_Results.csv")

getwd()

dir.create(
  "outputs/Member4_Final_Output",
  recursive = TRUE,
  showWarnings = FALSE
)

list.files("outputs/Member4_Final_Output")

file.exists("outputs/Member4_Final_Output/Silhouette_Results.csv")