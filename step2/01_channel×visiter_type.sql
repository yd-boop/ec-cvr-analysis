-- どの期間のデータか：2016/08/01 ～ 2016/11/30
-- どの粒度か：どのセッション（どのビジターのどの訪問）内で、どのチャネル×新規/リピート区分で、通過率がどうなっているのかをみたい。
-- 他のチャネル×新規/リピート区分でも、遷移後～商品詳細閲覧での離脱率が増えていれば、仮説①「リファラー元のサイトと遷移先の関連性が低く、購入確度の低いUserが流入してしまった」は立証できない。

WITH row_table AS (
  SELECT
    CASE
      WHEN _TABLE_SUFFIX BETWEEN '20160801' AND '20160930' THEN 'base'
      WHEN _TABLE_SUFFIX BETWEEN '20161001' AND '20161130' THEN 'compare'
    END AS period,
    channelGrouping,
    CASE WHEN totals.newVisits = 1 THEN 'new' ELSE 'repeat' END AS visitor_type,
    fullVisitorId,
    visitId,
    CASE WHEN totals.bounces IS NULL THEN 1 ELSE 0 END AS browse_flag,
    CASE WHEN h.eCommerceAction.action_type = '2' THEN 1 ELSE 0 END AS view_flag,
    CASE WHEN h.eCommerceAction.action_type = '3' THEN 1 ELSE 0 END AS cart_flag,
    CASE WHEN h.eCommerceAction.action_type = '5' THEN 1 ELSE 0 END AS checkout_flag,
    CASE WHEN totals.transactions >= 1 THEN 1 ELSE 0 END AS purchase_flag
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
    UNNEST(hits) AS h
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20161130'
),
aggr_table AS (
  SELECT
    period, channelGrouping, visitor_type, fullVisitorId, visitId,
    MAX(browse_flag) AS browse,
    MAX(view_flag) AS view,
    MAX(cart_flag) AS cart,
    MAX(checkout_flag) AS checkout,
    MAX(purchase_flag) AS purchase
  FROM row_table
  GROUP BY period, channelGrouping, visitor_type, fullVisitorId, visitId
)
SELECT
  channelGrouping, visitor_type, period,
  COUNT(*) AS sessions,
  COUNTIF(browse=1) AS browse_sessions,
  ROUND(COUNTIF(browse=1) / NULLIF(COUNT(*), 0), 3) AS browse_rate,
  ROUND(COUNTIF(browse=1 AND view=1) / NULLIF(COUNTIF(browse=1), 0), 3) AS view_pass_rate,
  ROUND(COUNTIF(browse=1 AND view=1 AND cart=1) / NULLIF(COUNTIF(browse=1 AND view=1), 0), 3) AS cart_pass_rate,
  ROUND(COUNTIF(browse=1 AND view=1 AND cart=1 AND checkout=1) / NULLIF(COUNTIF(browse=1 AND view=1 AND cart=1), 0), 3) AS checkout_pass_rate,
  ROUND(COUNTIF(browse=1 AND view=1 AND cart=1 AND checkout=1 AND purchase=1) / NULLIF(COUNTIF(browse=1 AND view=1 AND cart=1 AND checkout=1), 0), 3) AS purchase_pass_rate
FROM aggr_table
GROUP BY channelGrouping, visitor_type, period
ORDER BY channelGrouping, visitor_type, period;
