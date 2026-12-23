WITH agg AS (
  SELECT
    CASE
      WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
      WHEN _TABLE_SUFFIX BETWEEN '20161001' AND '20161130' THEN 'compare'
    END AS period,
    channelGrouping,
    COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))) AS sessions,
    COUNT(DISTINCT IF(totals.transactions >= 1,
      CONCAT(fullVisitorId, '-', CAST(visitId AS STRING)), NULL)) AS purchase_sessions
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
  GROUP BY period, channelGrouping
)
SELECT
  period,
  channelGrouping,
  sessions,
  purchase_sessions,
  SUM(sessions) OVER (PARTITION BY period) AS period_total,
  ROUND(sessions * 100 / SUM(sessions) OVER (PARTITION BY period), 2) AS session_share,
  ROUND(purchase_sessions * 100 / sessions, 2) AS cvr
FROM agg
ORDER BY channelGrouping, period
