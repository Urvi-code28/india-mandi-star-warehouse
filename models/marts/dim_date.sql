WITH date_spine AS (
    SELECT DISTINCT arrival_date AS date_day
    FROM {{ ref('stg_mandi_prices') }}
)

SELECT
    CAST(STRFTIME(date_day, '%Y%m%d') AS INTEGER) AS date_sk,
    date_day,
    EXTRACT(YEAR FROM date_day) AS year_num,
    EXTRACT(MONTH FROM date_day) AS month_num,
    STRFTIME(date_day, '%B') AS month_name,
    EXTRACT(DAY FROM date_day) AS day_of_month,
    STRFTIME(date_day, '%A') AS day_name,
    CASE WHEN EXTRACT(ISODOW FROM date_day) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend
FROM date_spine
