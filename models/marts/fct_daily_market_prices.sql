-- GRAIN: One row per market, commodity, variety, grade, and arrival date (market_sk + commodity_sk + variety_name + grade_name + date_sk).

WITH staged AS (
    SELECT * FROM {{ ref('stg_mandi_prices') }}
),

dim_commodity AS (
    SELECT commodity_sk, commodity_code, commodity_name
    FROM {{ ref('dim_commodity') }}
),

dim_market_ranked AS (
    SELECT
        market_sk,
        market_code,
        valid_from,
        valid_to,
        ROW_NUMBER() OVER (PARTITION BY market_code ORDER BY valid_from ASC) AS version_rank
    FROM {{ ref('dim_market_scd2') }}
)

SELECT
    MD5(
        s.market_code || '|' ||
        CAST(s.commodity_code AS VARCHAR) || '|' ||
        s.variety_name || '|' ||
        s.grade_name || '|' ||
        CAST(s.arrival_date AS VARCHAR)
    ) AS price_fact_sk,
    m.market_sk,
    c.commodity_sk,
    CAST(STRFTIME(s.arrival_date, '%Y%m%d') AS INTEGER) AS date_sk,
    s.variety_name,
    s.grade_name,
    s.min_price_inr,
    s.max_price_inr,
    s.modal_price_inr,
    (s.max_price_inr - s.min_price_inr) AS price_spread_inr
FROM staged s
LEFT JOIN dim_commodity c
    ON s.commodity_code = c.commodity_code
   AND s.commodity_name = c.commodity_name
LEFT JOIN dim_market_ranked m
    ON s.market_code = m.market_code
   AND (
       (s.arrival_date >= m.valid_from AND (s.arrival_date < m.valid_to OR m.valid_to IS NULL))
       OR (m.version_rank = 1 AND s.arrival_date < m.valid_from)
   )
