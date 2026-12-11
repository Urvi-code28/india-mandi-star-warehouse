# Indian Agricultural Mandi Wholesale Price Star-Schema Data Warehouse

An end-to-end dimensional data warehouse built over official Agmarknet wholesale commodity market prices sourced from **data.gov.in** (April–December 2026), engineered using **dbt Core**, **DuckDB**, and **Python**.

## 1. Analytical Question & Fact Table Grain
* **Business Question:** *How do daily wholesale modal prices and intraday price spreads (max minus min price per quintal) vary across Indian APMCs, crop groups, and seasons from April to December 2026?*
* **Fact Table Grain (`fct_daily_market_prices`):** One row per **market, commodity, variety, grade, and arrival date** (`market_sk` + `commodity_sk` + `variety_name` + `grade_name` + `date_sk`).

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
