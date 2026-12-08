-- =====================================================================
-- 02_data_profiling.sql
-- Phase 3 (Process): profile raw.events before cleaning.
-- Sections: inventory, completeness, validity, uniqueness,
--           cardinality, distribution.
-- =====================================================================
-- ---------------------------------------------------------------------
-- 0. Inventory: How many rows are we working with?.
-- ---------------------------------------------------------------------
SELECT SUM(rows_loaded) AS total_rows
FROM raw.load_log;
-- ---------------------------------------------------------------------
-- 1. Completeness: What's missing, and in which columns?
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE event_time IS NULL
            OR event_time = ''
    ) AS missing_event_time,
    COUNT(*) FILTER (
        WHERE event_type IS NULL
            OR event_type = ''
    ) AS missing_event_type,
    COUNT(*) FILTER (
        WHERE product_id IS NULL
            OR product_id = ''
    ) AS missing_product_id,
    COUNT(*) FILTER (
        WHERE category_id IS NULL
            OR category_id = ''
    ) AS missing_category_id,
    COUNT(*) FILTER (
        WHERE category_code IS NULL
            OR category_code = ''
    ) AS missing_category_code,
    COUNT(*) FILTER (
        WHERE brand IS NULL
            OR brand = ''
    ) AS missing_brand,
    COUNT(*) FILTER (
        WHERE price IS NULL
            OR price = ''
    ) AS missing_price,
    COUNT(*) FILTER (
        WHERE user_id IS NULL
            OR user_id = ''
    ) AS missing_user_id,
    COUNT(*) FILTER (
        WHERE user_session IS NULL
            OR user_session = ''
    ) AS missing_user_session
FROM raw.events;
-- ---------------------------------------------------------------------
-- 2. Validity: Do the values that are present make sense, and can they be converted to their proper types
-- ---------------------------------------------------------------------
SELECT -- Price -> NUMERIC
    COUNT(*) FILTER (
        WHERE price IS NOT NULL
            AND NOT pg_input_is_valid(price, 'numeric')
    ) AS invalid_price,
    COUNT(*) FILTER (
        WHERE pg_input_is_valid(price, 'numeric')
            AND price::NUMERIC = 0
    ) AS zero_price,
    COUNT(*) FILTER (
        WHERE pg_input_is_valid(price, 'numeric')
            AND price::NUMERIC < 0
    ) AS negative_price,
    MIN(
        CASE
            WHEN pg_input_is_valid(price, 'numeric') THEN price::NUMERIC
        END
    ) AS min_price,
    MAX(
        CASE
            WHEN pg_input_is_valid(price, 'numeric') THEN price::NUMERIC
        END
    ) AS max_price,
    -- IDs -> BIGINT
    COUNT(*) FILTER (
        WHERE product_id IS NOT NULL
            AND NOT pg_input_is_valid(product_id, 'bigint')
    ) AS invalid_product_id,
    COUNT(*) FILTER (
        WHERE category_id IS NOT NULL
            AND NOT pg_input_is_valid(category_id, 'bigint')
    ) AS invalid_category_id,
    COUNT(*) FILTER (
        WHERE user_id IS NOT NULL
            AND NOT pg_input_is_valid(user_id, 'bigint')
    ) AS invalid_user_id,
    -- Event time -> TIMESTAMPTZ (source format: 'YYYY-MM-DD HH:MM:SS UTC')
    COUNT(*) FILTER (
        WHERE event_time IS NOT NULL
            AND NOT pg_input_is_valid(event_time, 'timestamptz')
    ) AS invalid_event_time
FROM raw.events;
-- ---------------------------------------------------------------------
-- 3. Uniqueness: Are any rows exact duplicates?
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS duplicate_groups,
    SUM(copies - 1) AS extra_rows
FROM (
        SELECT COUNT(*) AS copies
        FROM raw.events
        GROUP BY event_time,
            event_type,
            product_id,
            category_id,
            category_code,
            brand,
            price,
            user_id,
            user_session
        HAVING COUNT(*) > 1
    ) d;
-- ---------------------------------------------------------------------
-- 4. Cardinality: how many distinct values each key column has
-- COUNT(DISTINCT ...) ignores NULLs.
-- ---------------------------------------------------------------------
SELECT COUNT(DISTINCT user_id) AS distinct_users,
    COUNT(DISTINCT user_session) AS distinct_sessions,
    COUNT(DISTINCT product_id) AS distinct_products,
    COUNT(DISTINCT category_id) AS distinct_category_ids,
    COUNT(DISTINCT category_code) AS distinct_category_codes,
    COUNT(DISTINCT brand) AS distinct_brands
FROM raw.events;
-- ---------------------------------------------------------------------
-- 5. Distribution: What does a typical price look like, how spread out are prices, and are there extreme outliers?
-- ---------------------------------------------------------------------
SELECT event_type,
    COUNT(*) AS events,
    percentile_cont(0.25) WITHIN GROUP (
        ORDER BY price::NUMERIC
    ) AS p25,
    percentile_cont(0.50) WITHIN GROUP (
        ORDER BY price::NUMERIC
    ) AS median,
    percentile_cont(0.75) WITHIN GROUP (
        ORDER BY price::NUMERIC
    ) AS p75,
    percentile_cont(0.95) WITHIN GROUP (
        ORDER BY price::NUMERIC
    ) AS p95,
    percentile_cont(0.99) WITHIN GROUP (
        ORDER BY price::NUMERIC
    ) AS p99,
    ROUND(AVG(price::NUMERIC), 2) AS mean
FROM raw.events
WHERE pg_input_is_valid(price, 'numeric')
GROUP BY event_type
ORDER BY event_type;
-- ---------------------------------------------------------------------
-- 6. Drill-downs: follow-up questions raised by Sections 1-5.
-- ---------------------------------------------------------------------
-- 6A. Which events have zero prices by event type
SELECT event_type,
    COUNT(*) AS events,
    COUNT(*) FILTER (
        WHERE price::NUMERIC = 0
    ) AS zero_price_events,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE price::NUMERIC = 0
        ) / COUNT(*),
        2
    ) AS pct_zero_price
FROM raw.events
GROUP BY event_type
ORDER BY event_type;
-- 6B. Which events are duplicated?
SELECT event_type,
    COUNT(*) AS duplicate_groups,
    SUM(copies - 1) AS extra_rows,
    MAX(copies) AS max_copies
FROM (
        SELECT event_type,
            COUNT(*) AS copies
        FROM raw.events
        GROUP BY event_time,
            event_type,
            product_id,
            category_id,
            category_code,
            brand,
            price,
            user_id,
            user_session
        HAVING COUNT(*) > 1
    ) d
GROUP BY event_type
ORDER BY extra_rows DESC;
-- 6C. The rows with no session
SELECT event_time,
    event_type,
    user_id,
    product_id,
    price,
    source_file
FROM raw.events
WHERE user_session IS NULL
    OR user_session = ''
ORDER BY event_time;
-- 6D. Can missing category names be recovered?
WITH per_category AS (
    SELECT category_id,
        COUNT(*) AS events,
        COUNT(category_code) AS events_with_code,
        -- counts non-NULL only
        COUNT(DISTINCT category_code) AS distinct_codes
    FROM raw.events
    GROUP BY category_id
)
SELECT COUNT(*) AS category_ids,
    COUNT(*) FILTER (
        WHERE events_with_code = 0
    ) AS ids_never_named,
    COUNT(*) FILTER (
        WHERE events_with_code BETWEEN 1 AND events - 1
    ) AS ids_partly_named,
    COUNT(*) FILTER (
        WHERE distinct_codes > 1
    ) AS ids_with_multiple_codes,
    SUM(events) FILTER (
        WHERE events_with_code = 0
    ) AS events_in_unnamed_ids,
    ROUND(
        100.0 * SUM(events) FILTER (
            WHERE events_with_code = 0
        ) / SUM(events),
        2
    ) AS pct_events_unnamed
FROM per_category;