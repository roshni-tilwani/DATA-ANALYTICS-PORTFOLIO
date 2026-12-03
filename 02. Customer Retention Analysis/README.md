# Customer Retention Analysis

Made by **Roshni Tilwani**

**The question:** which customers keep coming back, which are drifting away, and what should a UK online gift shop do about it?

**Tools:** SQL · Python (pandas) · Excel · Tableau

DASHBOARDS-
<img width="1408" height="881" alt="Screenshot 2026-12-03 at 8 12 12 AM" src="https://github.com/user-attachments/assets/c7212adf-2be9-4090-aa8c-73c8dbd20ff2" />
<img width="1408" height="881" alt="Screenshot 2026-12-03 at 8 12 01 AM" src="https://github.com/user-attachments/assets/b898ccd0-85d8-4468-9024-325777a9e318" />
---

## Key findings

- **5,878 customers** and **£17.74 million** in revenue (before refunds), Dec 2009 to Dec 2011.
- **Champions** are 25.1% of customers but bring **69.1% of revenue**.
- **At Risk** customers (824, or 14.0%) have spent £1.63 million but last bought about 370 days ago. If they all left, about **£817K a year** would be at stake.
- Retention is steady: **23.4%** of customers buy again one month after their first purchase, and 22.7% are still buying after 12 months.
- **November 2010** was the best revenue month (£1.17 million), a Christmas gifting peak.
- The United Kingdom has 91% of customers and **83% of revenue**.



*Each row is a group of customers who first bought in the same month. Darker means more of them were still buying.*

**Conclusion:** keep Champions happy first, because they bring most of the revenue. Send win-back offers to the At Risk customers, starting with the biggest spenders. A follow-up offer after the first order is the clearest way to improve retention.

---

## What I did

| Step | Tool | What it produced |
|---|---|---|
| 1. Clean and summarise | SQL (DB Browser for SQLite) | 1,067,371 raw rows cut to 805,549 real sales, then four summary tables: customers, monthly, countries and cohorts |
| 2. Segment and measure retention | Python (pandas) | RFM scores, four customer segments, a cohort retention table and heatmap, and the data file for Tableau |
| 3. Estimate the cost of losing customers | Excel | Segment summary, recommendations and a revenue-at-stake estimate with adjustable assumptions |
| 4. Present | Tableau | Two interactive dashboards |

**Segments.** Every customer is scored from 1 to 5 on how recently they bought, how often, and how much they spent.

| Segment | Meaning |
|---|---|
| Champions | Bought recently and buy often |
| Loyal | Still buying recently |
| At Risk | Used to buy often, now gone quiet |
| Lost | Bought rarely and has not been back for a long time |

---

## Repository

```
├── sql/
│   └── customer_retention_analysis.sql
├── notebooks/
│   └── Customer_Retention_Analysis.ipynb
├── excel/
│   └── Customer_Retention_Analysis.xlsx
├── data/
│   └── tableau_data.csv
├── images/
│   ├── dashboard1.png
│   ├── dashboard2.png
│   └── retention_heatmap.png
└── README.md
```

---

## Data

**Online Retail II**, UCI Machine Learning Repository: [archive.ics.uci.edu/dataset/502/online+retail+ii](https://archive.ics.uci.edu/dataset/502/online+retail+ii). It holds the transactions of a UK-based online gift shop between 1 Dec 2009 and 9 Dec 2011. Licence: CC BY 4.0.

> Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D

The raw file is not included here because of its size.

## How to reproduce

1. Download the dataset and save it as `online_retail_II.csv`. Import it into SQLite as a table called `raw`, then run `sql/customer_retention_analysis.sql`.
2. Export the four tables (`customers`, `monthly`, `countries`, `cohorts`) as CSV and run the notebook in Google Colab.
3. Open the Excel file, or connect `data/tableau_data.csv` in Tableau.

---

## Notes

- **Revenue is before refunds.** Cancelled orders (about £1.1 million, 6% of revenue) were removed rather than subtracted, so some customers' spend is overstated.
- A few customers bought from two countries. Each one is counted in the country where they spent the most.
- December 2011 is an incomplete month (the data ends on 9 Dec), so it is left out of the retention table and the smooth lines.
- I used Claude (an AI assistant) for help with code and layout images. I chose the question, checked the numbers and built the dashboards.
