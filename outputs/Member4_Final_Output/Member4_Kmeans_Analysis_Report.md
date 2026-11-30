# Customer Segmentation with K-means

## Member 4 analysis

### Aim

This analysis groups customers by how recently they purchased, how often they purchased, and how much they spent. The goal is to describe useful customer patterns in the RFM data, not to predict future behaviour.

### Data and preparation

The analysis uses `customer_rfm.csv`, which contains 4,333 customer records. Each customer has three measures:

- **Recency:** days between the customer's latest purchase and 10 December 2011, the reference date recorded in the project notes.
- **Frequency:** number of distinct invoices for that customer.
- **Monetary:** the sum of transaction `Total` for that customer. The source data does not specify the currency.

The three measures were standardized before clustering so that their different scales would not dominate the distance calculation. Monetary values were strongly skewed, so the script also tested a log10 transformation of Monetary and compared the resulting K-means solutions.

### Choosing the number of clusters

The final output uses the log-transformed Monetary values and **K = 3**. In the saved model comparison, the three-cluster solution had an average silhouette width of **0.424**, slightly higher than **0.418** for K = 4. The three-cluster model also gives a straightforward customer profile summary.

The file `Silhouette_Results.csv` records the earlier diagnostic scores calculated on the original, untransformed RFM values. Those scores should be read as a separate diagnostic, not as the final log-transformed model comparison. In particular, the high score for the untransformed K = 2 solution reflects a different model and does not contradict the final comparison between log-transformed K = 3 and K = 4.

### Customer groups

| Cluster | Customers | Share | Median recency | Median invoices | Median monetary value | Plain-language profile |
|---|---:|---:|---:|---:|---:|---|
| 1 | 867 | 20.01% | 13 days | 9 | 3,488.03 | Recent, frequent, higher-spending customers |
| 2 | 1,033 | 23.84% | 247 days | 1 | 289.96 | Long-inactive, one-invoice customers with lower spending |
| 3 | 2,433 | 56.15% | 41 days | 2 | 628.45 | More recently active customers with occasional purchases |

The profiles use medians because spending and purchase frequency are unevenly distributed. Cluster numbers are labels assigned by the algorithm; they do not imply an ordering or customer quality score.

### What the profiles suggest

- **Cluster 1** is the clearest group for retention attention. These customers have purchased recently and have the highest median frequency and monetary value. A loyalty benefit or carefully targeted appreciation offer may help retain them.
- **Cluster 2** may be suitable for a re-engagement test. Their last purchase was much longer ago and the typical customer made one invoice. A small, measured win-back campaign could test whether they respond.
- **Cluster 3** is the largest group. These customers have purchased more recently than Cluster 2 but have lower repeat frequency than Cluster 1. Relevant follow-up recommendations or a second-purchase promotion could be tested.

These are possible actions to test, not proven effects of the clustering.

### Limitations

K-means finds groups based on the selected numeric measures; it does not explain why customers behave this way. The segment descriptions are interpretations of the median values and have not been validated with campaign results. The source records are historical, so these patterns may not represent current customers. The monetary unit is not identified in the supplied data. Finally, silhouette width is a diagnostic rather than proof that these are the only or best business segments.

### Reproducing the outputs

Run `scripts/04_kmeans.R` from the repository root with `customer_rfm.csv` available there and the script's R packages installed. The script writes the customer assignments, profile and count tables, model comparison, and plots to `outputs/Member4_Final_Output/`.
