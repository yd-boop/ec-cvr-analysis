-- ステップ2 仮説②:着地ページ別の構成比(直帰でないセッション内)と閲覧通過率
WITH row_table AS (
  SELECT
    CASE
      WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
      ELSE 'compare'
    END AS period,
    fullVisitorId,
    visitId,
    h.hitNumber,
    h.page.pagePath,
    CASE WHEN totals.bounces IS NULL THEN 1 ELSE 0 END AS browse_flag,
    CASE WHEN h.eCommerceAction.action_type = '2' THEN 1 ELSE 0 END AS view_flag
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
    UNNEST(hits) AS h
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
),
aggr_table AS (
  SELECT
    period, fullVisitorId, visitId,
    MAX(CASE WHEN hitNumber = 1 THEN pagePath END) AS landing_page,
    MAX(browse_flag) AS browse,
    MAX(view_flag) AS view
  FROM row_table
  GROUP BY period, fullVisitorId, visitId
),
page_table AS (
  SELECT
    period, landing_page,
    COUNTIF(browse=1) AS browse_sessions,
    COUNTIF(browse=1) / SUM(COUNTIF(browse=1)) OVER (PARTITION BY period) AS page_share,
    COUNTIF(browse=1 AND view=1) / NULLIF(COUNTIF(browse=1), 0) AS view_pass_rate
  FROM aggr_table
  GROUP BY period, landing_page
),
top_pages AS (
  SELECT landing_page
  FROM page_table
  GROUP BY landing_page
  ORDER BY SUM(browse_sessions) DESC
  LIMIT 10
)
SELECT
  period, landing_page, browse_sessions,
  ROUND(page_share, 3) AS page_share,
  ROUND(view_pass_rate, 3) AS view_pass_rate
FROM page_table
WHERE landing_page IN (SELECT landing_page FROM top_pages)
ORDER BY landing_page, period;
