# PennyWise — GA4 Analytics Playground

A minimal personal finance dashboard that demonstrates **end-to-end Google Analytics 4 (GA4)** instrumentation — from browser-side event tracking all the way to BigQuery SQL for flattening the raw export.

> Before running, replace placeholder IDs in `index.html` and `sql/*.sql`:
> - GA4 Measurement ID: `G-XXXXXXXXXX`
> - BigQuery table: ``your-gcp-project.your_ga4_dataset.events_intraday_today``
>
> `.env.example` is included as a reference checklist only (this static project does not auto-read `.env`).

![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black)
![GA4](https://img.shields.io/badge/Google%20Analytics%204-E37400?logo=googleanalytics&logoColor=white)
![BigQuery](https://img.shields.io/badge/BigQuery-4285F4?logo=googlebigquery&logoColor=white)

---

## Preview

![PennyWise dashboard overview](assets/screenshots/dashboard.png)
*Replace with your homepage screenshot after loading `http://localhost:8000`.*

---

## What This Covers

| Layer | What's Demonstrated |
|---|---|
| **gtag.js Setup** | Async snippet loading, `debug_mode: true` for real-time DebugView |
| **User Identity** | `user_id` and custom user properties (`account_tier`) via `gtag('set', …)` |
| **Standard Events** | `login` (recommended event) and `purchase` (e-commerce event with `items[]`) |
| **Custom Events** | `log_expense` with custom parameters (`expense_category`, `expense_amount`) |
| **BigQuery Schema** | Mock `events_intraday_*` table that mirrors the GA4 daily export schema |
| **SQL Flattening** | `UNNEST` queries to extract nested `event_params` and `items` into flat rows |

---

## Project Structure

```
pennywise/
├── index.html              # Single-page dashboard UI
├── js/
│   └── tracking.js         # All gtag() calls — login, expense, purchase
├── sql/
│   ├── 01_mock_ga4_schema.sql   # CREATE TABLE + INSERT for mock GA4 data
│   └── 02_flatten_events.sql    # UNNEST queries to flatten nested exports
└── README.md
```

---

## Quick Start

### 1. Run Locally

No build step — just serve the static files:

```bash
# Python
python3 -m http.server 8000

# Node (npx)
npx serve .
```

Open `http://localhost:8000` and interact with the three cards (Sign In, Log Expense, Go Premium).

![GA4 Realtime overview](assets/screenshots/realtime_OV_GA.png)
*Replace with a screenshot from GA4 Realtime report after triggering events.*

### 2. Verify Events in GA4 DebugView

1. Open **GA4 → Admin → DebugView**.
2. Events (`login`, `log_expense`, `purchase`) appear in real-time because `debug_mode: true` is set in the config.

![GA4 DebugView timeline](assets/screenshots/Debugmode.png)
*Replace with a screenshot showing all three events in DebugView.*

### 3. Run the BigQuery SQL

```bash
# In the BigQuery console or bq CLI:
# Step 1 — create the mock table with sample rows
bq query --use_legacy_sql=false < sql/01_mock_ga4_schema.sql

# Step 2 — flatten and query
bq query --use_legacy_sql=false < sql/02_flatten_events.sql
```

![BigQuery flattened results](assets/screenshots/GA_query.png)
*Replace with query result rows from `02_flatten_events.sql`.*

---

## Events Reference

### `login`
| Parameter | Value |
|---|---|
| `method` | `"simulated"` |

Also sets `user_id = "PW-98765"` and user property `account_tier = "free"`.

### `log_expense` *(custom)*
| Parameter | Type | Example |
|---|---|---|
| `expense_category` | string | `"Groceries"` |
| `expense_amount` | int | `50` |
| `currency` | string | `"USD"` |

### `purchase` *(e-commerce)*
| Parameter | Type | Example |
|---|---|---|
| `transaction_id` | string | `"TXN-1710700000000"` |
| `value` | float | `9.99` |
| `currency` | string | `"USD"` |
| `items[].item_id` | string | `"PW-PREMIUM"` |
| `items[].item_name` | string | `"PennyWise Premium"` |
| `items[].price` | float | `9.99` |
| `items[].quantity` | int | `1` |

---

## BigQuery: Flattening GA4 Exports

GA4 exports events into BigQuery with deeply nested `ARRAY<STRUCT<…>>` columns. The SQL in `sql/02_flatten_events.sql` shows the canonical pattern:

```sql
SELECT
  e.event_date,
  cat.value.string_value AS expense_category,
  amt.value.int_value    AS expense_amount
FROM `your-gcp-project.your_ga4_dataset.events_intraday_today` AS e,
  UNNEST(e.event_params) AS cat,
  UNNEST(e.event_params) AS amt
WHERE e.event_name = 'log_expense'
  AND cat.key = 'expense_category'
  AND amt.key = 'expense_amount';
```

---

## Tech Stack

- **Frontend:** Vanilla HTML + CSS + JS (zero dependencies)
- **Analytics:** GA4 via gtag.js
- **Data Warehouse:** BigQuery (mock schema provided)

---

## License

MIT
