# SQL E-Commerce Sales Analysis

A GitHub-ready beginner portfolio project that uses **MySQL 8** to analyze a small, fictional online store dataset. The project covers relational tables, joins, grouping, subqueries, CTEs, `CASE`, and window functions.

> **Dataset note:** Every customer, product, order, price, cost, and transaction is synthetic. Results are practice examples and do not describe a real business.

## Project files

```text
SQL-Ecommerce-Sales-Analysis/
├── dataset/
│   ├── customers.csv
│   ├── orders.csv
│   ├── order_items.csv
│   └── products.csv
├── database_setup.sql
├── insert_data.sql
├── ecommerce_analysis.sql
└── README.md
```

## Database design

- `customers` — one row per fictional customer.
- `products` — one row per product, with synthetic list price and estimated unit cost.
- `orders` — one row per order and its customer, date, and status.
- `order_items` — product lines within orders, including quantity and transaction price.

Relationships: one customer can have many orders; one order can have many order items; each order item refers to one product. Primary and foreign keys enforce those links.

## Quick start in MySQL Workbench (Mac)

1. Open MySQL Workbench and connect to your MySQL 8 server.
2. Open `database_setup.sql` (**File → Open SQL Script…**) and click the lightning bolt to run it. It creates a separate schema named `ecommerce_sales_analysis` and four tables. It does not change `Ecommerce_project`.
3. Open `insert_data.sql` from the project root and run it. The script reads the four CSVs from the `dataset/` folder using `LOAD DATA LOCAL INFILE`. If Workbench/server local file loading is disabled, use the fallback below.
4. Open and run `ecommerce_analysis.sql`. For easier learning, select and run one numbered query at a time.
5. Confirm the four row counts are 20 customers, 15 products, 180 orders, and 280 order items.

### CSV import fallback

If local file loading is disabled, run `database_setup.sql`, then in Workbench use **Table Data Import Wizard** on each CSV. Choose the matching existing table and map columns by header. Import in this order: `customers.csv`, `products.csv`, `orders.csv`, `order_items.csv` so referenced rows exist first. Importing CSVs is equivalent to running `insert_data.sql`.

> **Rerunning setup:** `database_setup.sql` drops and recreates the four tables inside `ecommerce_sales_analysis`. Re-import the CSVs afterward. The separate `Ecommerce_project` database is untouched.

## Dataset summary

| Table | Rows | Description |
|---|---:|---|
| customers | 20 | Fictional customers in India |
| products | 15 | Products across six categories |
| orders | 180 | Orders dated in 2025 |
| order_items | 280 | Product lines with quantities and transaction prices |

Order statuses: 100 Delivered, 40 Shipped, and 40 Cancelled. Product costs are synthetic estimates and set below listed prices for sensible positive example margins.

## Business questions (20)

1. Did the dataset load with the expected row counts?
2. What are delivered order count, revenue, and average order value?
3. What order counts and item values appear by status?
4. How does delivered revenue trend by month?
5. What is month-over-month revenue change?
6. Which categories generate the most revenue and units?
7. Which products lead delivered sales?
8. Which customers contribute the most delivered revenue?
9. Which states generate the most delivered revenue?
10. What estimated gross profit and margin does each product generate?
11. Which customers have repeat delivered orders?
12. How do products rank inside each category?
13. When was each customer's first delivered purchase?
14. What share of revenue does each category contribute?
15. Which delivered orders have multi-product baskets?
16. What is the order cancellation rate?
17. Which customers have no delivered orders?
18. Which weekdays have the highest delivered sales?
19. Which products are above average in delivered revenue?
20. How do customers segment by delivered spend?

## Verified example KPIs

The following were recalculated from the included CSV files. Sales KPIs count only **Delivered** orders; revenue is `quantity × order_items.unit_price`.

- **Delivered revenue:** ₹285,706.70
- **Delivered orders:** 100
- **Average order value:** ₹2,857.07
- **Top category:** Fashion, ₹108,659.60 (38.03% of delivered revenue)
- **Top product:** Everyday Sneakers, ₹73,446.60
- **Cancelled orders:** 40 of 180 (22.22%)

These are reproducible toy-data outputs, not forecasts or real company results. Revenue is item value only; shipping, tax, refunds, and payment settlement are not modeled. Estimated margin uses the invented `products.unit_cost` values.

## Upload to GitHub

1. Create a GitHub repository named `SQL-Ecommerce-Sales-Analysis` (or your preferred name). You can leave it empty; do not add another README.
2. Unzip the download and open the `SQL-Ecommerce-Sales-Analysis` folder.
3. On the new repository page choose **Add file → Upload files**. Drag the `dataset` folder and the four root files (`database_setup.sql`, `insert_data.sql`, `ecommerce_analysis.sql`, and `README.md`) into the upload area.
4. Add a commit message such as `Add SQL e-commerce sales analysis project` and click **Commit changes**.
5. Check that GitHub shows the README and the `dataset` folder at the repository top level.
