# Market Basket Analysis with Apriori

## Member 5 analysis

### What the analysis looks for

This analysis checks which products tend to appear together on the same invoice. It uses presence-based baskets: an item is counted once per invoice, even if it appears on multiple rows. The results describe patterns in the observed transactions; they do not show that one product caused another to be purchased.

### Data and method

The script reads the cleaned retail transaction file, `retail_cleaned.csv`. It removes rows without an invoice number, product description, or quantity; blank descriptions; cancellation invoices; and quantities of zero or less. It then keeps one record for each invoice-product pair and groups products by invoice.

The saved run contains **18,400 invoice baskets**. Apriori was run with minimum support of **1%**, minimum confidence of **30%**, and a minimum rule length of two items. At this basket count, a 1% support threshold means a pattern must occur in at least **184 invoices**. After sorting by lift and removing redundant rules and rules with lift of 1 or less, **593 rules** remained.

The cleaned data is packaged in [data/retail_cleaned.zip](../../data/retail_cleaned.zip). Apriori can read that archive directly. You can also extract the CSV into `data/` or set `RETAIL_CSV` to its path. Run `scripts/05_apriori.R` from the repository root with the required R packages installed. Results are written to `outputs/Member5_Apriori_Final_Output/`.

### Main findings

The strongest rule by lift was:

> **{Regency tea plate green, Regency tea plate roses} => {Regency tea plate pink}**

It occurred on **185 invoices** (about **1.01%** of all baskets). Among invoices containing the green plate and roses design, **80.79%** also included the pink plate. Its lift was **66.36**, meaning the full combination occurred about 66 times as often as would be expected if the items were independent in these baskets.

Several other high-lift rules involved the same Regency tea plate designs. The rule from pink plate and roses to green plate had **93.91% confidence** and **64.00 lift**, also on 185 invoices. These related rules suggest the designs are frequently bought together in this dataset.

Other notable pairings included Poppy's Playhouse bedroom and kitchen items appearing with the living room item (**186 invoices; 73.23% confidence; 53.47 lift**) and the Regency sugar bowl green appearing with the Regency milk jug pink (**206 invoices; 76.87% confidence; 52.00 lift**).

### How the results could be used

The patterns suggest products that could be tested together in recommendations, displays, or bundles. The tea plate designs and coordinated Playhouse pieces are examples. Before acting on these findings, check stock, margins, and whether the same combinations appear in a later period. The rules describe only a small portion of all invoices, so they should guide experiments rather than be treated as a general description of every shopper.

### Threshold choice and limitations

The thresholds balance the number of results with how often a pattern occurs. With confidence held at 30%, raising support to 2% left 65 rules; lowering it to 0.5% produced 4,520. Raising confidence to 50% while keeping support at 1% left 275 rules. The selected settings gave a manageable set of 593 rules for review, but other choices could produce different findings.

Support, confidence, and lift should be considered together. Lift can be very high for a pairing that still appears on relatively few invoices. Association does not establish causation. The analysis also does not account for customer characteristics, prices, promotions, stock availability, or seasonality. Its findings apply to the supplied historical dataset and may not carry over to another period or retailer.

### Files

- `member5_association_rules.csv` contains the retained rules and their support, confidence, coverage, lift, and invoice count.
- `member5_item_frequency.png` shows the most frequent products.
- `member5_rules_scatter.png` compares support and confidence for the strongest rules.
- `member5_top_rules_by_lift.png` presents the six highest-lift rules in a readable chart.

![Top six association rules by lift](member5_top_rules_by_lift.png)

*This report was prepared with AI writing assistance from the saved analysis outputs. Please review it and follow the course's AI-use and disclosure requirements.*
