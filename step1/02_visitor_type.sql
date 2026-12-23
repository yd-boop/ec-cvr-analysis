-- ① 新規/リピート別の構成比 + ② CVR(base / compare)
-- 新規/リピート×期間ごとにセッション数・購入セッション数を集計し、
-- 期間全体のセッション数で割って構成比、購入セッション数÷セッション数でCVRを出す。

WITH agg AS (
  SELECT
    CASE
      WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
      WHEN _TABLE_SUFFIX BETWEEN '20161001' AND '20161130' THEN 'compare'
    END AS period,
    CASE
      WHEN visitNumber = 1 THEN 'new'
      WHEN visitNumber >= 2 THEN 'repeat'
    END AS visitor_type,
    COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))) AS sessions,
    COUNTIF(totals.transactions >= 1) AS purchase_sessions
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
  GROUP BY period, visitor_type
)

SELECT
  period,
  visitor_type,
  sessions,
  purchase_sessions,
  SUM(sessions) OVER (PARTITION BY period) AS period_total,
  ROUND(sessions * 100 / SUM(sessions) OVER (PARTITION BY period),2) AS session_share,
  ROUND((purchase_sessions * 100 / sessions),2) AS cvr
FROM agg
ORDER BY visitor_type, period
