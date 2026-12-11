SELECT
    MD5(market_code || '|' || CAST(dbt_valid_from AS VARCHAR)) AS market_sk,
    market_code,
    market_name,
    district_name,
    state_name,
    CAST(dbt_valid_from AS DATE) AS valid_from,
    CAST(dbt_valid_to AS DATE) AS valid_to,
    CASE WHEN dbt_valid_to IS NULL THEN TRUE ELSE FALSE END AS is_current
FROM {{ ref('market_snapshot') }}
