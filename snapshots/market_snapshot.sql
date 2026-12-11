{% snapshot market_snapshot %}

{{
    config(
      target_schema='snapshots',
      unique_key='market_code',
      strategy='check',
      check_cols=['district_name', 'state_name'],
      invalidate_hard_deletes=True
    )
}}

SELECT DISTINCT
    market_code,
    market_name,
    district_name,
    state_name
FROM {{ ref('stg_mandi_prices') }}

{% endsnapshot %}
