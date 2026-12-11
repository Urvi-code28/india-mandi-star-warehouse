-- Fails if modal price is negative/zero, below min_price, or above max_price
SELECT
    price_fact_sk,
    min_price_inr,
    modal_price_inr,
    max_price_inr
FROM {{ ref('fct_daily_market_prices') }}
WHERE modal_price_inr <= 0
   OR modal_price_inr < min_price_inr
   OR modal_price_inr > max_price_inr
