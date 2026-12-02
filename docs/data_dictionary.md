# Data Dictionary

## Source

|                 |                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------- |
| **Dataset**     | _eCommerce behavior data from multi category store_ (REES46 Marketing Platform, via Kaggle) |
| **Files used**  | `2019-Oct.csv`, `2019-Nov.csv`                                                              |
| **Period**      | 2019-10-01 00:00:00 UTC – 2019-11-30 23:59:59 UTC (61 days)                                 |
| **Raw size**    | 13.6 GB (Oct 5.21 GB · Nov 8.38 GB)                                                         |
| **Grain**       | One row = one user event (a view, cart or purchase of one product)                          |
| **Loaded into** | `raw.events` (PostgreSQL), via `src/load_raw_events.py`                                     |

## Load summary

| File         | Rows loaded     | Load time   | Reconciled with table |
| ------------ | --------------- | ----------- | --------------------- |
| 2019-Oct.csv | 42,448,764      | 184.6 s     | ✅                    |
| 2019-Nov.csv | 67,501,979      | 252.6 s     | ✅                    |
| **Total**    | **109,950,743** | **437.2 s** | ✅                    |

## Event types

| `event_type` | Meaning                              | Rows        | Share |
| ------------ | ------------------------------------ | ----------- | ----- |
| `view`       | A user viewed a product page         | 104,335,509 | 94.9% |
| `cart`       | A user added a product to their cart | 3,955,446   | 3.6%  |
| `purchase`   | A user purchased a product           | 1,659,788   | 1.5%  |

There is **no `remove_from_cart` event** in this dataset.

## Columns: `raw.events`

All columns are stored as `TEXT` in the raw layer. Types are enforced in the clean layer (Phase 3).

| Column          | Planned clean type | Description                                                               | Notes                                                                         |
| --------------- | ------------------ | ------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `event_time`    | `TIMESTAMPTZ`      | When the event happened                                                   | Stored in **UTC**, in the format `YYYY-MM-DD HH:MM:SS UTC`                    |
| `event_type`    | `TEXT`             | Type of action: `view`, `cart` or `purchase`                              | See _Event types_ above                                                       |
| `product_id`    | `BIGINT`           | Unique product identifier                                                 |                                                                               |
| `category_id`   | `BIGINT`           | Unique product category identifier                                        |                                                                               |
| `category_code` | `TEXT`             | Category name as a dot-separated hierarchy, e.g. `electronics.smartphone` | **Can be missing**; split into top-level category and sub-category in Phase 3 |
| `brand`         | `TEXT`             | Brand name, in lowercase                                                  | **Can be missing**                                                            |
| `price`         | `NUMERIC(10,2)`    | Product price at the time of the event                                    | **Currency not stated** in the source                                         |
| `user_id`       | `BIGINT`           | Permanent user identifier                                                 | Same user across sessions                                                     |
| `user_session`  | `TEXT`             | Session identifier                                                        | Per the source, a new session starts when a user returns after a long pause   |
| `source_file`   | `TEXT`             | The CSV the row came from                                                 | Added by the loader for **data lineage**; not in the original data            |

## Known limitations

- **No order ID or quantity.** Each `purchase` row is one product, so items bought together can only be grouped by `user_session`.
- **No `remove_from_cart` event,** so carts emptied before leaving can't be detected.
- **No checkout steps, shipping, payment, device, traffic-source or demographic data.**
- **User history only within the 61-day window;** behaviour before October 2019 is unknown.
- Missing values in `category_code` and `brand`, and price outliers, are **quantified in Phase 3** (see the data quality report).

## Supporting table: `raw.load_log`

| Column         | Type                 | Description                   |
| -------------- | -------------------- | ----------------------------- |
| `source_file`  | `TEXT` (primary key) | Name of the loaded CSV        |
| `rows_loaded`  | `BIGINT`             | Rows copied into `raw.events` |
| `load_seconds` | `NUMERIC`            | Time taken to load the file   |
| `loaded_at`    | `TIMESTAMPTZ`        | When the load completed       |
