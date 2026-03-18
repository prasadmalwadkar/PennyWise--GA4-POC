-- 02_flatten_events.sql
-- Flattens the mock GA4 export table created by 01_mock_ga4_schema.sql.
-- Run this AFTER 01 to see clean, columnar output immediately.

-- =========================================================================
-- Part A: Flatten log_expense events
-- =========================================================================

SELECT
  e.event_date,
  e.event_timestamp,
  e.user_pseudo_id,
  cat.value.string_value  AS expense_category,
  amt.value.int_value     AS expense_amount,
  cur.value.string_value  AS currency
FROM
  `your-gcp-project.your_ga4_dataset.events_intraday_today` AS e,
  UNNEST(e.event_params) AS cat,
  UNNEST(e.event_params) AS amt,
  UNNEST(e.event_params) AS cur
WHERE
  e.event_name = 'log_expense'
  AND cat.key  = 'expense_category'
  AND amt.key  = 'expense_amount'
  AND cur.key  = 'currency';

-- =========================================================================
-- Part B: Flatten purchase events (event_params + items array)
-- =========================================================================

SELECT
  e.event_date,
  e.event_timestamp,
  e.user_pseudo_id,
  txn.value.string_value  AS transaction_id,
  val.value.float_value   AS purchase_value,
  cur.value.string_value  AS currency,
  item.item_id,
  item.item_name,
  item.price              AS item_price,
  item.quantity           AS item_quantity
FROM
  `your-gcp-project.your_ga4_dataset.events_intraday_today` AS e,
  UNNEST(e.event_params) AS txn,
  UNNEST(e.event_params) AS val,
  UNNEST(e.event_params) AS cur,
  UNNEST(e.items)        AS item
WHERE
  e.event_name = 'purchase'
  AND txn.key  = 'transaction_id'
  AND val.key  = 'value'
  AND cur.key  = 'currency';
