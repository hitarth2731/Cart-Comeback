# Data Quality Report

**Table profiled:** `raw.events` (109,950,743 rows, Oct–Nov 2019)
**Script:** [`sql/02_data_profiling.sql`](../sql/02_data_profiling.sql) (requires PostgreSQL 16+ for `pg_input_is_valid`)
**Phase:** 3 (Process), Step 1
**Date:** 2026-12-08

## Summary

The raw data is in good shape for analysis. Every value converts cleanly to its
planned type, there are no negative prices or extreme outliers, and only 0.12% of
rows need to be removed. The two material issues are **missing category names
(32.2% of events)**, which are structural and cannot be recovered, and
**duplicate cart events (3.2% of cart events)**, which would inflate cart counts
and cart value if left in.

## Method

Profiling covered five dimensions of data quality, followed by drill-downs into
each anomaly found:

| Section | Dimension    | Question                                                                  |
| ------- | ------------ | ------------------------------------------------------------------------- |
| 0       | Inventory    | How many rows are there?                                                  |
| 1       | Completeness | What is missing, and where?                                               |
| 2       | Validity     | Can every value be converted to its planned type, and does it make sense? |
| 3       | Uniqueness   | Are any rows exact duplicates?                                            |
| 4       | Cardinality  | How many distinct users, sessions, products, categories and brands?       |
| 5       | Distribution | What does a typical price look like, and are there outliers?              |
| 6       | Drill-downs  | Follow-up questions raised by Sections 1–5                                |

## Findings

### 1. Completeness

| Column                                                                      | Missing    | Share   |
| --------------------------------------------------------------------------- | ---------- | ------- |
| `event_time`, `event_type`, `product_id`, `category_id`, `price`, `user_id` | 0          | 0%      |
| `category_code`                                                             | 35,413,780 | 32.21%  |
| `brand`                                                                     | 15,331,243 | 13.94%  |
| `user_session`                                                              | 12         | <0.001% |

Both NULLs and empty strings were checked. All missing values are NULL.

### 2. Validity

- **0 invalid values** in `price`, `product_id`, `category_id`, `user_id` and `event_time`.
- **0 negative prices.**
- **256,761 zero prices** (0.23% of events).
- Price range: **0.00 – 2,574.07** (currency not stated in the source).

### 3. Uniqueness

- **75,652** groups of identical rows, containing **130,739** extra rows (0.12%).

### 4. Cardinality

| Measure                | Distinct values |
| ---------------------- | --------------- |
| Users                  | 5,316,649       |
| Sessions               | 23,016,650      |
| Products               | 206,876         |
| Category IDs           | 691             |
| Category codes (names) | 129             |
| Brands                 | 4,303           |

About 4.3 sessions per user and about 4.8 events per session.

### 5. Distribution (price)

| Event    | Events      | p25   | Median | p75    | p95      | p99      | Mean   |
| -------- | ----------- | ----- | ------ | ------ | -------- | -------- | ------ |
| view     | 104,335,509 | 66.93 | 163.97 | 360.11 | 1,003.85 | 1,704.01 | 291.11 |
| cart     | 3,955,446   | 86.75 | 174.73 | 363.30 | 1,003.37 | 1,616.49 | 300.25 |
| purchase | 1,659,788   | 84.92 | 174.02 | 370.64 | 1,007.97 | 1,628.07 | 304.35 |

- Prices are **right-skewed**: the mean is about 1.75× the median, so the median is used as the typical price.
- **No extreme outliers**: the maximum is about 1.5× p99.
- Carted and purchased prices are nearly identical. This is noted as something to test in
  Phase 4 (hypothesis H1), not as a finding.

### 6. Drill-downs

**6A. Zero prices by event type**
| Event | Zero-price events | Share of that event type |
|---|---|---|
| view | 252,203 | 0.24% |
| cart | 4,558 | 0.12% |
| purchase | 0 | 0.00% |

No purchase has a zero price, so revenue is unaffected.

**6B. Duplicates by event type**
| Event | Duplicate groups | Extra rows | Share of that event type | Max copies |
|---|---|---|---|---|
| cart | 71,961 | 126,985 | 3.21% | 78 |
| view | 3,606 | 3,669 | <0.01% | 4 |
| purchase | 85 | 85 | 0.01% | 2 |

The extra rows sum to 130,739, matching Section 3. Duplicates are almost entirely
cart events, possibly logging repeats or repeated quantity clicks; the data has no
quantity column, so the two cannot be told apart.

**6C. Rows with no session**
All 12 are `cart` events, spread across both months, each with a different timestamp.

**6D. Category names**
| Measure | Value |
|---|---|
| Category IDs | 691 |
| IDs that never have a name | 414 |
| IDs named on some rows but not others | 0 |
| IDs with more than one name | 0 |
| Events in unnamed IDs | 35,413,780 (32.21%) |

Missing category names are **structural**: whole category IDs have no name, and
every named ID has exactly one name. Missing names cannot be filled in, but unnamed
categories can still be analysed by `category_id`.

## Cleaning decisions

See [decision_log.md](decision_log.md), entries 5–11.

| Issue                   | Action                                                                           |
| ----------------------- | -------------------------------------------------------------------------------- |
| Exact duplicates        | Keep one row per group; record `duplicate_count`                                 |
| Zero prices             | Keep events; set price to NULL; flag with `is_zero_price`                        |
| No session (12 rows)    | Exclude                                                                          |
| Missing `category_code` | Label `unknown`; keep `category_id`; split into `category_main` / `category_sub` |
| Missing `brand`         | Label `unknown`                                                                  |
| Price outliers          | No removal                                                                       |
| Time zone               | Keep UTC                                                                         |

## Expected clean row count

|                                       | Rows            |
| ------------------------------------- | --------------- |
| Raw rows                              | 109,950,743     |
| − Extra duplicate rows                | 130,739         |
| − Rows with no session                | 12              |
| **= Expected rows in `clean.events`** | **109,819,992** |

## Impact on the analysis

- **Abandonment rate (session level) is unaffected by duplicates,** because a session either has a cart event or it doesn't.
- **Category analysis (Q3)** covers 67.8% of events by name; the remaining 32.2% are reported as `unknown` and can be broken down by `category_id`.
- **Price and cart-value metrics** exclude the 256,761 zero-price events.
- **Hour-of-day analysis (Q5)** is reported in UTC.
