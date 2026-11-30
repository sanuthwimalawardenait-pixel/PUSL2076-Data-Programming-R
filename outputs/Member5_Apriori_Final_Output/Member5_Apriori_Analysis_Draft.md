# Member 5: Apriori market basket analysis

> **Working draft prepared with AI assistance.** Review the figures and wording, adapt this section to the group's report and your own understanding, and follow the assessment's AI-use requirements before submission.

## Method

This analysis looks for products that appear on the same invoice. We removed rows with missing invoice numbers, product descriptions or quantities, blank descriptions, cancellation invoices and non-positive quantities. Each invoice was then treated as one basket, with repeated listings of the same product counted once. The cleaned data contained **18,400 invoice baskets**.

We used the Apriori algorithm with minimum support of **0.01**, minimum confidence of **0.30** and a minimum rule length of two items. We sorted the rules by lift and removed redundant rules and rules with lift at or below 1. This left **593 rules** for review.

## Main findings

The highest-lift rule was **{REGENCY TEA PLATE GREEN, REGENCY TEA PLATE ROSES} ⇒ {REGENCY TEA PLATE PINK}**. It appeared in **185 invoices**, or **1.01%** of the baskets. Of the invoices containing both the green tea plate and the roses design, **80.79%** also contained the pink tea plate. Its lift was **66.36**, showing that this combination occurred much more often than would be expected if the products were purchased independently.

A related rule, **{REGENCY TEA PLATE PINK, REGENCY TEA PLATE ROSES} ⇒ {REGENCY TEA PLATE GREEN}**, also appeared in **185 invoices**. Its confidence was **93.91%** and its lift was **64.00**. The single-item rule **{REGENCY TEA PLATE PINK} ⇒ {REGENCY TEA PLATE GREEN}** had support of **1.10%**, confidence of **90.18%** and lift of **61.46**. Together, these rules suggest that the Regency tea plate designs are often bought together in this dataset.

Other high-lift patterns included **{POPPY'S PLAYHOUSE BEDROOM, POPPY'S PLAYHOUSE KITCHEN} ⇒ {POPPY'S PLAYHOUSE LIVINGROOM}** (186 invoices; support **1.01%**, confidence **73.23%**, lift **53.47**) and **{REGENCY SUGAR BOWL GREEN} ⇒ {REGENCY MILK JUG PINK}** (206 invoices; support **1.12%**, confidence **76.87%**, lift **52.00**).

These patterns could be used to test product recommendations, grouped displays or bundles for related designs. Since each rule covers only about one percent of invoices, the results should not be treated as typical of most purchases. Any action should be tested against stock availability, profit margins and sales from another time period.

## Threshold choice

The thresholds affect how many rules the analysis returns. Keeping confidence at **0.30**, increasing support to **0.02** left **65 rules**, while reducing support to **0.005** produced **4,520 rules** after the same filtering. At support **0.01**, increasing confidence to **0.50** left **275 rules**, compared with **593** at confidence **0.30**. The selected settings provide a manageable number of rules while requiring each pattern to appear in roughly **184 or more invoices**. They are a practical choice for this analysis, rather than the only possible settings.

## Limitations

Association rules show that products occur together; they do not show that buying one product caused a customer to buy another. Some lift values are very high even though the rules cover only a small share of invoices, so lift should be considered alongside support, confidence and invoice count. The baskets record whether a product appeared on an invoice, not how many units were purchased. This analysis also does not account for customer characteristics, prices, promotions, product availability or changes over time. Different threshold settings would produce a different set of rules.

## Figure and data

The chart below compares the six highest-lift rules. Bar length represents lift; the labels show lift, confidence and support.

![Top six association rules by lift](member5_top_rules_by_lift.png)

The complete rule table is in [member5_association_rules.csv](member5_association_rules.csv). The analysis script is [05_apriori.R](../../scripts/05_apriori.R).
