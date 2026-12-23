WITH base_data AS (
  -- 手順1:チャネル × 新規/リピート × 期間 の粒度で集計(中間テーブル)
  SELECT
    CASE
      WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
      WHEN _TABLE_SUFFIX BETWEEN '20161001' AND '20161130' THEN 'compare'
    END AS period,
    channelGrouping AS channel,
    CASE
      WHEN totals.newVisits = 1 THEN 'new'
      ELSE 'repeat'
    END AS visitor_type,
    COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))) AS sessions,
    COUNTIF(totals.transactions >= 1) AS purchase_sessions
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
  GROUP BY period, channel, visitor_type
)

-- 手順2:期間全体のセッション数を付与し、構成比とCVRを算出
SELECT
  channel,
  visitor_type,
  period,
  sessions,
  SUM(sessions) OVER (PARTITION BY period) AS period_sessions,
  purchase_sessions,
  ROUND(SAFE_DIVIDE(sessions * 100, SUM(sessions) OVER (PARTITION BY period)), 3) AS composition_ratio_pct,
  ROUND(SAFE_DIVIDE(purchase_sessions * 100, sessions), 3) AS cvr_pct
FROM base_data
-- 手順3:並び替え
ORDER BY channel, visitor_type, period;
