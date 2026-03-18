-- 01_mock_ga4_schema.sql
-- Creates a mock GA4 BigQuery export table so the flatten query can be
-- demoed immediately without waiting for the 24-hour daily export.

CREATE OR REPLACE TABLE `your-gcp-project.your_ga4_dataset.events_intraday_today` (
  event_date      STRING,
  event_timestamp INT64,
  event_name      STRING,
  event_params    ARRAY<STRUCT<
                    key   STRING,
                    value STRUCT<
                      string_value STRING,
                      int_value    INT64,
                      float_value  FLOAT64,
                      double_value FLOAT64
                    >
                  >>,
  user_pseudo_id  STRING,
  items           ARRAY<STRUCT<
                    item_id   STRING,
                    item_name STRING,
                    price     FLOAT64,
                    quantity  INT64
                  >>
);

INSERT INTO `your-gcp-project.your_ga4_dataset.events_intraday_today`
  (event_date, event_timestamp, event_name, event_params, user_pseudo_id, items)
VALUES
  -- Row 1: log_expense event
  (
    '20260318',
    1710720000000000,
    'log_expense',
    [
      STRUCT('expense_category' AS key,
             STRUCT('Groceries' AS string_value, CAST(NULL AS INT64) AS int_value,
                    CAST(NULL AS FLOAT64) AS float_value, CAST(NULL AS FLOAT64) AS double_value) AS value),
      STRUCT('expense_amount',
             STRUCT(CAST(NULL AS STRING), 50, CAST(NULL AS FLOAT64), CAST(NULL AS FLOAT64))),
      STRUCT('currency',
             STRUCT('USD', CAST(NULL AS INT64), CAST(NULL AS FLOAT64), CAST(NULL AS FLOAT64)))
    ],
    'abc123def456',
    []
  ),
  -- Row 2: purchase event
  (
    '20260318',
    1710720060000000,
    'purchase',
    [
      STRUCT('transaction_id' AS key,
             STRUCT('TXN-1710700000000' AS string_value, CAST(NULL AS INT64) AS int_value,
                    CAST(NULL AS FLOAT64) AS float_value, CAST(NULL AS FLOAT64) AS double_value) AS value),
      STRUCT('value',
             STRUCT(CAST(NULL AS STRING), CAST(NULL AS INT64), 9.99, CAST(NULL AS FLOAT64))),
      STRUCT('currency',
             STRUCT('USD', CAST(NULL AS INT64), CAST(NULL AS FLOAT64), CAST(NULL AS FLOAT64)))
    ],
    'abc123def456',
    [
      STRUCT('PW-PREMIUM' AS item_id, 'PennyWise Premium' AS item_name,
             9.99 AS price, 1 AS quantity)
    ]
  );
