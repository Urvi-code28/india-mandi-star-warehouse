WITH raw_source AS (
    SELECT *
    FROM read_csv_auto('data/raw/*/*.csv', union_by_name=True)
),

cleaned AS (
    SELECT
        COALESCE(
            TRY_CAST("Arrival_Date" AS DATE),
            TRY_STRPTIME(TRIM(CAST("Arrival_Date" AS VARCHAR)), '%d/%m/%Y')::DATE
        ) AS arrival_date,
        TRIM(CAST("State" AS VARCHAR)) AS state_name,
        TRIM(CAST("District" AS VARCHAR)) AS district_name,
        TRIM(CAST("Market" AS VARCHAR)) AS market_name,
        MD5(LOWER(TRIM(CAST("Market" AS VARCHAR)) || '|' || TRIM(CAST("State" AS VARCHAR)))) AS market_code,
        CAST("Commodity_Code" AS INTEGER) AS commodity_code,
        TRIM(CAST("Commodity" AS VARCHAR)) AS commodity_name,
        TRIM(CAST("Variety" AS VARCHAR)) AS variety_name,
        TRIM(CAST("Grade" AS VARCHAR)) AS grade_name,
        CAST("Min_Price" AS DECIMAL(10, 2)) AS min_price_inr,
        CAST("Max_Price" AS DECIMAL(10, 2)) AS max_price_inr,
        CAST("Modal_Price" AS DECIMAL(10, 2)) AS modal_price_inr
    FROM raw_source
    WHERE "Market" IS NOT NULL
      AND "Commodity" IS NOT NULL
      AND "Arrival_Date" IS NOT NULL
)

SELECT *
FROM cleaned
WHERE arrival_date IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY market_code, commodity_code, variety_name, grade_name, arrival_date
    ORDER BY modal_price_inr DESC
) = 1
