-- Click Psychology: SQL
-- Dataset: UCI Online Shoppers Purchasing Intention (12,330 sessions)
-- Tool: DB Browser for SQLite
-- Setup: imported the CSV as a table called shoppers_raw

-- ---------------------------------------------------------------
-- 1. Data checks
-- ---------------------------------------------------------------

-- row count (12330)
SELECT COUNT(*) FROM shoppers_raw;

-- buyers vs non-buyers (FALSE 10422, TRUE 1908)
SELECT Revenue, COUNT(*) FROM shoppers_raw GROUP BY Revenue;

-- months in the data (Jan and Apr are missing)
SELECT Month, COUNT(*) FROM shoppers_raw GROUP BY Month;

-- visitor types
SELECT VisitorType, COUNT(*) FROM shoppers_raw GROUP BY VisitorType;

-- duplicates (12205 unique rows, so 125 exact copies)
-- there is no session ID, so I kept all rows
SELECT COUNT(*) FROM (SELECT DISTINCT * FROM shoppers_raw);

-- average pages for buyers and non-buyers (31.3 vs 52.4)
-- used this to set the cutoff at 30 pages
SELECT Revenue,
       COUNT(*) AS sessions,
       ROUND(AVG(Administrative + Informational + ProductRelated), 1) AS avg_pages
FROM shoppers_raw
GROUP BY Revenue;

-- ---------------------------------------------------------------
-- 2. Rules
-- ---------------------------------------------------------------
-- total pages = Administrative + Informational + ProductRelated
-- total minutes = the three duration columns added up, divided by 60
-- few pages = fewer than 30, many pages = 30 or more
-- Impulse buyer  = bought, fewer than 30 pages
-- Researcher     = bought, 30 or more pages
-- Window shopper = did not buy, fewer than 30 pages
-- Hesitator      = did not buy, 30 or more pages
-- urgency level (SpecialDay): none = 0, far = up to 0.4, close = above 0.4
-- conversion rate = buyers / sessions * 100

-- ---------------------------------------------------------------
-- 3. Tables
-- ---------------------------------------------------------------

-- sessions_clean: one row per session with the new columns
CREATE TABLE sessions_clean AS
WITH base AS (
  SELECT *,
    CAST(Administrative AS INTEGER) + CAST(Informational AS INTEGER) + CAST(ProductRelated AS INTEGER) AS total_pages,
    ROUND((CAST(Administrative_Duration AS REAL) + CAST(Informational_Duration AS REAL) + CAST(ProductRelated_Duration AS REAL)) / 60.0, 1) AS total_minutes,
    CASE WHEN Revenue IN ('TRUE','True','true','1') THEN 1 ELSE 0 END AS bought
  FROM shoppers_raw
)
SELECT *,
  CASE
    WHEN CAST(SpecialDay AS REAL) = 0 THEN 'No special day'
    WHEN CAST(SpecialDay AS REAL) <= 0.4 THEN 'Special day far'
    ELSE 'Special day close'
  END AS urgency_level,
  CASE
    WHEN bought = 1 AND total_pages < 30 THEN 'Impulse buyer'
    WHEN bought = 1 THEN 'Researcher'
    WHEN total_pages < 30 THEN 'Window shopper'
    ELSE 'Hesitator'
  END AS shopper_type
FROM base;

-- check: shopper types add up to 12330
SELECT shopper_type, COUNT(*) FROM sessions_clean GROUP BY shopper_type;

-- kpi_monthly: sessions, buyers and conversion per month
CREATE TABLE kpi_monthly AS
SELECT Month,
  CASE Month WHEN 'Feb' THEN 2 WHEN 'Mar' THEN 3 WHEN 'May' THEN 5
    WHEN 'June' THEN 6 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
    WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12 END AS month_num,
  COUNT(*) AS sessions,
  SUM(bought) AS buyers,
  ROUND(100.0 * SUM(bought) / COUNT(*), 1) AS conversion_pct
FROM sessions_clean
GROUP BY Month;

-- check: should be 0
SELECT COUNT(*) FROM kpi_monthly WHERE month_num IS NULL;

-- funnel_summary: conversion by how many pages were viewed
CREATE TABLE funnel_summary AS
SELECT
  CASE WHEN total_pages <= 1 THEN '1. Up to 1 page'
       WHEN total_pages < 10 THEN '2. 2 to 9 pages'
       WHEN total_pages < 30 THEN '3. 10 to 29 pages'
       ELSE '4. 30+ pages' END AS browsing_depth,
  COUNT(*) AS sessions,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_sessions,
  SUM(bought) AS buyers,
  ROUND(100.0 * SUM(bought) / COUNT(*), 1) AS conversion_pct
FROM sessions_clean
GROUP BY browsing_depth;

-- urgency_summary: conversion by closeness to a special day
CREATE TABLE urgency_summary AS
SELECT urgency_level,
  COUNT(*) AS sessions,
  SUM(bought) AS buyers,
  ROUND(100.0 * SUM(bought) / COUNT(*), 1) AS conversion_pct
FROM sessions_clean
GROUP BY urgency_level;

-- check (No special day 16.5, far 6.4, close 6.0)
SELECT * FROM urgency_summary;

-- segment_summary: the four shopper types
CREATE TABLE segment_summary AS
SELECT shopper_type,
  COUNT(*) AS sessions,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_sessions,
  ROUND(AVG(total_pages), 1) AS avg_pages,
  ROUND(AVG(total_minutes), 1) AS avg_minutes,
  ROUND(100 * AVG(CAST(ExitRates AS REAL)), 1) AS avg_exit_rate_pct,
  ROUND(100 * AVG(CAST(BounceRates AS REAL)), 1) AS avg_bounce_rate_pct
FROM sessions_clean
GROUP BY shopper_type;

-- visitor_summary: new vs returning visitors
CREATE TABLE visitor_summary AS
SELECT VisitorType,
  COUNT(*) AS sessions,
  SUM(bought) AS buyers,
  ROUND(100.0 * SUM(bought) / COUNT(*), 1) AS conversion_pct
FROM sessions_clean
GROUP BY VisitorType;

-- check (New 24.9, Other 18.8, Returning 13.9)
SELECT * FROM visitor_summary;

-- traffic_summary: conversion by traffic type
CREATE TABLE traffic_summary AS
SELECT CAST(TrafficType AS INTEGER) AS traffic_type,
  COUNT(*) AS sessions,
  SUM(bought) AS buyers,
  ROUND(100.0 * SUM(bought) / COUNT(*), 1) AS conversion_pct
FROM sessions_clean
GROUP BY traffic_type;
