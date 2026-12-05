E-Commerce Sales Analysis (MySQL 8)

A relational SQL analysis of e-commerce sales data that turns raw orders into business KPIs: revenue trends, product and category performance, customer value segmentation, and estimated profitability. The project is written in MySQL 8 and uses CTEs, window functions, and conditional aggregation throughout.

The analysis runs against four related tables in the ecommerce_sales_analysis database:

Table	Purpose	Expected rows
customers	Customer master data, including name and state	20
products	Product catalog with category and unit cost	15
orders	Order header with customer, order date, and status	180
order_items	Order lines with product, quantity, and unit price	280

Relationships: orders.customer_id → customers.customer_id, order_items.order_id → orders.order_id, order_items.product_id → products.product_id

Project Structure
.
├── ecommerce_analysis.sql   # 20 analytical queries, grouped by business topic
└── README.md
How to Run

Requirements: MySQL 8.0 or later (window functions and CTEs require 8.0+).

sql
-- 1. Create and load the schema and data (see note below)
SOURCE schema.sql;
SOURCE data.sql;

-- 2. Run the analysis script
SOURCE ecommerce_analysis.sql;

Query 01 validates row counts after loading. If the counts do not match the expected values (20, 15, 180, 280), check the data load before reviewing results.

Analysis Overview
#	Query	Technique	Business Area
01	Data validation	Scalar subqueries	Data quality
02	Overall delivered KPIs	CTE, aggregation	Executive summary
03	Revenue by order status	Conditional grouping	Order pipeline
04	Monthly delivered revenue	DATE_FORMAT, grouping	Trends
05	Month-over-month change	LAG() window function	Growth
06	Category revenue and units	Multi-table join	Merchandising
07	Top 10 products	Join, LIMIT	Product performance
08	Top customers	Join, LIMIT	Customer value
09	Revenue by state	Join, grouping	Geography
10	Gross profit and margin by product	Derived metrics, NULLIF	Profitability
11	Repeat customers	HAVING	Retention
12	Product rank within category	DENSE_RANK() with PARTITION BY	Category analysis
13	First purchase per customer	CTE, MIN()	Cohort entry
14	Category share and cumulative share	SUM() OVER()	Revenue concentration
15	Multi-product baskets	COUNT(DISTINCT), HAVING	Basket analysis
16	Cancellation rate	Conditional aggregation	Operations
17	Customers with no delivered orders	LEFT JOIN anti-join	Activation
18	Revenue by weekday	DAYNAME(), WEEKDAY()	Demand timing
19	Above-average products	Nested subquery	Benchmarking
20	Customer value segmentation	CASE, COALESCE, LEFT JOIN	Segmentation
SQL Techniques Demonstrated
Common Table Expressions (CTEs) for readable, multi-step logic
Window functions including LAG(), DENSE_RANK(), and running totals with SUM() OVER()
Joins across three to four tables, including LEFT JOIN anti-joins to find missing relationships
Nested subqueries for dynamic benchmarks, such as comparing products to the average
Conditional aggregation with CASE and boolean sums for status-based metrics
Null-safe arithmetic with NULLIF and COALESCE to prevent division-by-zero and null errors
Date handling with DATE_FORMAT, DAYNAME, and WEEKDAY
Consistent KPI logic with a single documented rule (Delivered-only) applied across all queries
Assumptions and Limitations
Revenue is calculated from the unit_price stored on each order line, so later price changes do not affect historical results.
Unit costs are fictional and used only to demonstrate margin analysis. Estimated profit should not be treated as actual profitability.
Only Delivered orders count as sales. Other statuses are reported separately in query 03 and 16.
Segment thresholds (₹7,000 and ₹15,000) are illustrative and can be adjusted to match business targets.
Possible Extensions
Add cohort retention analysis by first purchase month
Calculate Customer Lifetime Value (CLV) and RFM (Recency, Frequency, Monetary) scores
Build a Power BI or Tableau dashboard on top of the query outputs
Parameterize date ranges and thresholds using stored procedures or views
