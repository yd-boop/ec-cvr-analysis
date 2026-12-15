SELECT
  FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', date)) AS month,
  COUNT(DISTINCT visitID) AS sessions,
  COALESCE(SUM(totals.transactions),0) AS orders,
  COUNTIF(totals.transactions >= 1) AS purchase_sessions,
  ROUND(COUNTIF(totals.transactions >= 1) * 100 / COUNT(DISTINCT visitID),2) AS cvr
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX < '20170801'
GROUP BY month
ORDER BY month;
