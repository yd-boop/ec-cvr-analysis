-- base(2016年8〜9月)と compare(2016年10〜11月)の全体CVR
SELECT
  CASE
  WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
  WHEN _TABLE_SUFFIX BETWEEN '20161001' AND '20161130' THEN 'compare'
  END AS period,
  COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))) AS sessions,
  COUNTIF(totals.transactions >= 1) AS purchase_sessions,
  ROUND(COUNTIF(totals.transactions >= 1) * 100
    / COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))), 2) AS cvr
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
GROUP BY period
ORDER BY period;
