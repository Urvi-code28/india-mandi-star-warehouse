WITH distinct_commodities AS (
    SELECT DISTINCT
        commodity_code,
        commodity_name
    FROM {{ ref('stg_mandi_prices') }}
)

SELECT
    MD5(CAST(commodity_code AS VARCHAR) || '|' || LOWER(commodity_name)) AS commodity_sk,
    commodity_code,
    commodity_name,
    CASE
        WHEN LOWER(commodity_name) IN ('rice', 'wheat', 'maize', 'bajra', 'jowar', 'paddy(dhan)(common)') THEN 'Cereals'
        WHEN LOWER(commodity_name) IN ('tomato', 'potato', 'onion', 'brinjal', 'cabbage', 'cauliflower', 'bhindi(ladies finger)') THEN 'Vegetables'
        WHEN LOWER(commodity_name) IN ('apple', 'banana', 'mango', 'orange', 'grapes', 'pomegranate') THEN 'Fruits'
        WHEN LOWER(commodity_name) IN ('arhar (tur/red gram)(whole)', 'bengal gram(gram)(whole)', 'green gram (moong)(whole)', 'black gram (urd beans)(whole)') THEN 'Pulses'
        ELSE 'Other Commodities'
    END AS commodity_group
FROM distinct_commodities
