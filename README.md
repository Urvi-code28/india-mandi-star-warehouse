# Indian Agricultural Mandi Wholesale Price Star-Schema Data Warehouse

An end-to-end dimensional data warehouse built over official Agmarknet wholesale commodity market prices sourced from **data.gov.in** (April–December 2026), engineered using **dbt Core**, **DuckDB**, and **Python**.

## 1. Analytical Question & Fact Table Grain
- **Business Question:** *How do daily wholesale modal prices and intraday price spreads (max minus min price per quintal) vary across Indian APMCs, crop groups, and seasons from April to December 2026?*
- **Fact Table Grain (`fct_daily_market_prices`):** One row per **market, commodity, variety, grade, and arrival date** (`market_sk` + `commodity_sk` + `variety_name` + `grade_name` + `date_sk`).

## 2. Star-Schema Architecture

```mermaid
erDiagram
    fct_daily_market_prices {
        varchar price_fact_sk PK
        varchar market_sk FK
        varchar commodity_sk FK
        integer date_sk FK
        varchar variety_name
        varchar grade_name
        decimal min_price_inr
        decimal max_price_inr
        decimal modal_price_inr
        decimal price_spread_inr
    }
    dim_market_scd2 {
        varchar market_sk PK
        varchar market_code
        varchar market_name
        varchar district_name
        varchar state_name
        date valid_from
        date valid_to
        boolean is_current
    }
    dim_commodity {
        varchar commodity_sk PK
        integer commodity_code
        varchar commodity_name
        varchar commodity_group
    }
    dim_date {
        integer date_sk PK
        date date_day
        integer year_num
        integer month_num
        varchar month_name
        integer day_of_month
        varchar day_name
        boolean is_weekend
    }
    dim_market_scd2 ||--o{ fct_daily_market_prices : market_sk
    dim_commodity ||--o{ fct_daily_market_prices : commodity_sk
    dim_date ||--o{ fct_daily_market_prices : date_sk
```

## 3. How to Reproduce & Run Locally
1. Clone this repository and enter `india-mandi-star-warehouse`.
2. Create a Python virtual environment and install packages:
   ```bash
   python -m venv venv
   .\venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
3. Copy `profiles.yml.example` to `~/.dbt/profiles.yml` (`%USERPROFILE%\.dbt\profiles.yml` on Windows).
4. Run the pipeline:
   ```bash
   dbt debug
   dbt run --select stg_mandi_prices
   dbt snapshot
   dbt run --select marts
   dbt test
   dbt docs generate
   ```

## 4. Three Analytical Questions Answered by the Warehouse

### Q1: Which commodities show the widest average intraday price spread?
```sql
SELECT c.commodity_name, c.commodity_group, COUNT(*) AS observations,
       ROUND(AVG(f.modal_price_inr), 2) AS avg_modal_price_inr,
       ROUND(AVG(f.price_spread_inr), 2) AS avg_daily_spread_inr
FROM main.fct_daily_market_prices f
JOIN main.dim_commodity c ON f.commodity_sk = c.commodity_sk
GROUP BY 1, 2
ORDER BY avg_daily_spread_inr DESC
LIMIT 5;
```

### Q2: How do average wholesale modal prices trend across months (Apr–Dec 2026)?
```sql
SELECT d.year_num, d.month_num, d.month_name, COUNT(*) AS market_records,
       ROUND(AVG(f.modal_price_inr), 2) AS avg_modal_price_inr
FROM main.fct_daily_market_prices f
JOIN main.dim_date d ON f.date_sk = d.date_sk
GROUP BY 1, 2, 3
ORDER BY d.year_num, d.month_num;
```

![Monthly Average Wholesale Modal Price Trend](docs/monthly_price_trend.png)

### Q3: Which currently active mandis record the highest wholesale trading volume?
```sql
SELECT m.state_name, m.district_name, m.market_name, COUNT(*) AS total_listings,
       ROUND(AVG(f.modal_price_inr), 2) AS avg_modal_price_inr
FROM main.fct_daily_market_prices f
JOIN main.dim_market_scd2 m ON f.market_sk = m.market_sk
WHERE m.is_current = TRUE
GROUP BY 1, 2, 3
ORDER BY total_listings DESC
LIMIT 5;
```
