# Olist E-Commerce Sales Analysis

An end-to-end analysis of about 99,000 orders from a Brazilian online marketplace, using **SQL, Python and Tableau**. I wanted to understand how sales grew, how well deliveries went, and how delivery affects customer satisfaction.

DASHBOARD-

<img width="1408" height="881" alt="Screenshot 2026-12-03 at 8 23 58 AM" src="https://github.com/user-attachments/assets/9ba7d40c-f0d9-4f76-b27e-d2c7e9ef53b5" />

---

## Business questions

1. How has revenue changed over time, and when did it peak?
2. Which product categories bring in the most revenue?
3. How often are orders delivered on time?
4. Do late deliveries hurt customer reviews?
5. Which states generate the most revenue, and where is delivery slowest?
6. How many customers come back to buy again?
7. How do customers pay?

## Dataset

The [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle. It contains nine linked tables (orders, items, payments, reviews, customers, products, sellers, geolocation and category translations) with 99,441 orders. I analysed **January 2017 to August 2018**, the months with enough orders to show reliable trends. All amounts are in Brazilian reais (BRL).

## Tools

| Tool | Used for |
|---|---|
| SQL (DB Browser for SQLite) | Importing the data, cleaning it, and building seven dashboard-ready tables |
| Python (pandas, matplotlib) | Answering the business questions with charts and written conclusions |
| Tableau Public | The final interactive dashboard |

## Project structure

```
olist-ecommerce-analysis/
├── README.md
├── sql/
│   └── olist_queries_final.sql
├── python/
│   └── olist_analysis_final.ipynb
├── data/
│   └── dash_*.csv
└── dashboard/
    └── dashboard.png
```

## How I built it

**1. SQL.** I imported the raw files into SQLite and wrote queries using joins, CASE WHEN, date functions, CTEs and window functions. The queries build seven tables for the dashboard: orders, monthly KPIs, categories, states, delivery performance, payments and sellers. All queries are in `sql/olist_queries_final.sql`.

**2. Python.** In `python/olist_analysis_final.ipynb` I loaded the tables with pandas and made seven charts, each followed by a short conclusion.

**3. Tableau.** I built a dashboard with three KPI cards (latest month against the previous month) and five charts: monthly revenue, top categories, on-time delivery rate, revenue by state, and review score by delivery outcome.

## Definitions

- **Revenue** is the item price only. Freight is not included.
- Canceled and unavailable orders are excluded from revenue.
- **Late** means delivered after the estimated delivery date.

## Key findings

- **Revenue peaked in November 2017 at BRL 1.00M**, which fits Black Friday demand, and stayed between BRL 0.85M and BRL 0.99M through 2018.
- **Ten categories produce 62.4% of revenue.** The biggest are health_beauty, watches_gifts and bed_bath_table.
- **Late deliveries lower reviews by 1.73 stars:** late orders average 2.57 against 4.29 for on-time orders.
- **On-time delivery was at or above 90% in 16 of 20 months.** The weakest month was March 2018, at 78.6%.
- **São Paulo is the largest market** at BRL 5.16M. The slowest deliveries go to remote northern states such as RR, AP and AM (26 to 29 days on average).
- **Only 3.0% of customers ordered more than once.**
- **Credit cards account for 78.3% of payment value.**
- **Latest month (August 2018):** revenue BRL 849K (-3.3%), orders 6,421 (+3.0%) and average order value BRL 132.20 (-6.2%) compared with July.

## Recommendations

- Reduce late deliveries, especially in remote states, since they have the biggest effect on customer satisfaction.
- Build ways to bring first-time buyers back, because repeat purchases are very low.
- Plan stock and delivery capacity ahead of peak months like November.

## How to reproduce

1. Download the dataset from Kaggle and import the CSV files into a SQLite database.
2. Run the queries in `sql/olist_queries_final.sql` to build the `dash_` tables, then export them as CSV files.
3. Put the CSV files next to the notebook and run `python/olist_analysis_final.ipynb`.
4. Open the Tableau dashboard from the link above.

## About me

I'm Roshni Tilwani, a business analytics student building my portfolio.

- LinkedIn: www.linkedin.com/in/roshni-tilwani-3a2a94319
