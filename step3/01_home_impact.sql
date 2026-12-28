WITH row_table AS (
  SELECT
    IF(_TABLE_SUFFIX <= '20160930', 'base', 'compare') AS period,
    fullVisitorId,
    visitId,
    h.hitNumber,
    h.page.pagePath,
    IF(totals.bounces IS NULL, 1, 0) AS browse_flag,
    IF(h.eCommerceAction.action_type = '2', 1, 0) AS view_flag,
    IF(h.eCommerceAction.action_type = '3', 1, 0) AS cart_flag,
    IF(h.eCommerceAction.action_type = '5', 1, 0) AS checkout_flag,
    IF(totals.transactions >= 1, 1, 0) AS purchase_flag
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
    UNNEST(hits) AS h
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
),
aggr_table AS (
  SELECT
    period, fullVisitorId, visitId,
    MAX(IF(hitNumber = 1, pagePath, NULL)) AS landing_page,
    MAX(browse_flag) AS browse,
    MAX(view_flag) AS view,
    MAX(cart_flag) AS cart,
    MAX(checkout_flag) AS checkout,
    MAX(purchase_flag) AS purchase
  FROM row_table
  GROUP BY period, fullVisitorId, visitId
)
SELECT
  period,
  COUNTIF(browse=1) AS browse_sessions,
  COUNTIF(browse=1 AND view=1) AS view_sessions,
  ROUND((COUNTIF(browse=1 AND view=1) / COUNTIF(browse=1)), 4) AS view_pass_rate,
  COUNTIF(browse=1 AND view=1 AND cart=1 AND checkout=1 AND purchase=1) AS funnel_purchase_sessions,
  ROUND((COUNTIF(browse=1 AND view=1 AND cart=1 AND checkout=1 AND purchase=1) /
  COUNTIF(browse=1 AND view=1)), 4) AS view_to_purchase_rate,
  COUNTIF(purchase=1) AS all_purchase_sessions
FROM aggr_table
WHERE landing_page = '/home'
GROUP BY period
ORDER BY period;
