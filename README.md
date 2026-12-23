# Seller Retention on Olist

Do an online marketplace's sellers keep selling? This group project follows 1,351 sellers on Olist, a Brazilian e-commerce marketplace, who made a sale in the first quarter of 2018, and checks which of them sold again in the second.

**Dashboard:** [Seller Retention Analysis on Tableau Public](https://public.tableau.com/views/OlistSellerRetention/SellerRetentionAnalysis), my copy of the [team workbook](https://public.tableau.com/views/BU7141_Group6_Friday/SellerRetentionAnalysis) published by Martinas Jucys Brady

## What we found

- **76.4% of sellers came back.** 1,032 of the 1,351 sellers had at least one delivered order in the next quarter.
- **Sales value separates them most clearly.** Sellers with more than R$1,000 of sales in Q1 had 91.4% retention, against 66.5% for the rest.
- **Regions differ, but some are small.**

  | Region | Sellers | Retention |
  |---|---|---|
  | Southeast | 983 | 79.1% |
  | South | 293 | 70.3% |
  | Central-West | 46 | 69.6% |
  | Northeast | 28 | 57.1% |
  | North | 1 | 0% |

- **Late deliveries go with lower review scores.** Scores drop as soon as an order passes its estimated delivery date.

These are associations, not causes. A seller with no Q2 orders may not have left the platform, and the data is from 2018.

## The database

The data sits in a MySQL 8 database with 11 tables and 9 foreign keys. It covers 99,441 orders and 3,095 sellers.

```mermaid
erDiagram
    region_state ||--o{ sellers : "located in"
    sellers ||--o| seller_retention_summary : "summarised by"
    sellers ||--o{ order_items : "sells"
    orders ||--o{ order_items : "contains"
    products ||--o{ order_items : "listed in"
    category_translation |o--o{ products : "classifies"
    orders ||--o{ review_orders : "reviewed in"
    reviews ||--o{ review_orders : "covers"
    marketing_qualified_leads ||--o| closed_deals : "converts to"
```

Three design choices:

- **Reviews are split into two tables.** One review can cover several orders, so `reviews` holds the score and dates, and `review_orders` links each review to its orders. This brings the design to second normal form.
- **Regions have their own table.** Sellers only carry a state code, so `region_state` adds the state name and region without repeating them for every seller.
- **`closed_deals.seller_id` has no foreign key.** Only 380 of the 842 sellers in that table ever made a sale, so a foreign key would reject valid rows.

## Files

| File | What it is |
|---|---|
| `sql/schema.sql` | Creates the 11 tables, keys and checks |
| `sql/retention_queries.sql` | Reproduces the retention figures above |

The data is not included. To rebuild the database, run `schema.sql` in MySQL 8, then load the two public datasets below. They need cleaning first, and the cleaning scripts are not in this repo, so results from the raw files may differ slightly.

## Data

- [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- [Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist)

## Team and credits

Group 6 project for Data Management and Visualisation, MSc in Business Analytics and AI in Management, Trinity Business School, October 2026: Anni Cong, Marialena Georgiou, Ola Lønøy Bjørshol, Krish Gupta, Martinas Jucys Brady and Christine Jose Chittilappilly.

- **Krish Gupta:** built the database structure, then imported and checked the final database.
- **Marialena Georgiou:** cleaned and loaded the data.
- **Martinas Jucys Brady:** published the Tableau workbook.

The team used AI tools during the project, including Claude (Anthropic) to draft the cleaning, summary table and foreign key scripts. Claude also helped write this README and `retention_queries.sql` afterwards.
