# Click Psychology

What 12,330 online shopping sessions say about impulse, urgency and hesitation.

I wanted to know what a shopper's behaviour tells a marketer. When do people buy, when do they hesitate, and does a special day like Valentine's Day push them to buy faster? I used SQL, Python and Tableau to find out.

DASHBOARD-
<img width="1408" height="881" alt="Screenshot 2026-12-03 at 8 16 09 AM" src="https://github.com/user-attachments/assets/d8f770bb-89d1-410d-834b-9988a1462121" />

<img width="1408" height="881" alt="Screenshot 2026-12-03 at 8 16 16 AM" src="https://github.com/user-attachments/assets/ff57c45e-e0a5-4e23-a7d7-973814be8311" />


## The data

The [Online Shoppers Purchasing Intention Dataset](https://archive.ics.uci.edu/dataset/468/online+shoppers+purchasing+intention+dataset) from the UCI Machine Learning Repository (CC BY 4.0).

- 12,330 browsing sessions from one online shop over one year
- 1,908 sessions ended in a purchase and 10,422 did not, so the overall conversion rate is 15.5%
- Columns include pages viewed, time spent, bounce and exit rates, closeness to a special day, month, visitor type, traffic type and whether the visitor bought

## Questions I answered

1. Where do shoppers drop off?
2. Does being close to a special day help (the FOMO question)?
3. Who are the impulse buyers, researchers, window shoppers and hesitators?
4. Do new and returning visitors behave differently?
5. Which months and traffic types do best?
6. What are the warning signs that a shopper is about to leave?

## What I found

- **Browsing and buying go together.** Conversion rises from 1.3% for sessions with 1 page or fewer to 23.0% for sessions with 30 or more pages.
- **A special day did not help.** Sessions close to a special day converted at 6.0%, against 16.5% for sessions with no special day. A chi-square test gives a p-value of 1.8e-15, so the gap is real.
- **Most sessions never turn into a purchase.** Window shoppers are 56.3% of sessions and hesitators 28.2%. Impulse buyers are 7.0%.
- **New visitors convert better than returning visitors.** 24.9% against 13.9% (p-value 5.9e-31).
- **November is the best month** at 25.4%. Traffic 8 has the highest conversion (27.7%) among traffic types with at least 100 sessions.
- **Quick exits rarely buy.** The average exit rate is 4.7% for non-buyers and 2.0% for buyers.

## How I built it

**SQL (DB Browser for SQLite).** I imported the CSV, checked it, and wrote the business rules below. One script builds seven tables: a clean session table with new columns, and six summary tables. I used `CASE WHEN`, `CAST`, a CTE and a window function. Totals reconcile to 12,330 sessions and 1,908 buyers.

**Python (Google Colab).** I answered the six questions with charts, ran two chi-square tests, and fitted a simple logistic regression to rank which behaviours push a shopper toward or away from buying. I left out `PageValues` on purpose, because it is measured on pages seen before a purchase and nearly gives away the answer.

**Tableau Public.** Two dashboards built from one file. The Overview page has KPI tiles, a line chart, a donut chart, a bar chart and a side panel of insight cards. The Shopper Types page has a segments table, traffic types, sessions by month and browsing depth.

## Business rules

- Total pages = Administrative + Informational + ProductRelated pages
- Few pages is fewer than 30. Many pages is 30 or more.
- **Impulse buyer:** bought, fewer than 30 pages
- **Researcher:** bought, 30 or more pages
- **Window shopper:** did not buy, fewer than 30 pages
- **Hesitator:** did not buy, 30 or more pages
- Urgency level comes from the special-day column: none (0), far (up to 0.4), close (above 0.4)
- Conversion rate = buyers / sessions

## Limits

- The data shows behaviour, not feelings. "Impulse" and "hesitation" are labels I built from behaviour.
- Traffic types are anonymous numbers, so I cannot say which one is Instagram or Google.
- 125 rows are exact copies of other rows. There is no session ID, so I kept them.
- January and April are missing, and February has only 184 sessions, so I did not build a finding on it.
- The results show links between things, not causes.

## Files

```
data/       exported CSV tables
sql/        click_psychology.sql
python/     click_psychology_python.ipynb
dashboard/  dashboard screenshots
```

## How to run it

1. Download the dataset from the link above and import the CSV into DB Browser for SQLite as a table called `shoppers_raw`.
2. Run `sql/click_psychology.sql` and export the tables as CSV files.
3. Open `python/click_psychology_python.ipynb` in Google Colab and upload `sessions_clean.csv`.
4. Connect `sessions_clean.csv` in Tableau Public to rebuild the dashboards.

## Tools

SQL (SQLite), Python (pandas, matplotlib, scipy, scikit-learn), Tableau Public
