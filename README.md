\# Indian Agricultural Mandi Wholesale Price Star-Schema Data Warehouse



An end-to-end dimensional data warehouse built over official Agmarknet wholesale commodity market prices sourced from \*\*data.gov.in\*\* (April–December 2026), engineered using \*\*dbt Core\*\*, \*\*DuckDB\*\*, and \*\*Python\*\*.



\## 1. Analytical Question \& Fact Table Grain

\* \*\*Business Question:\*\* \*How do daily wholesale modal prices and intraday price spreads (max minus min price per quintal) vary across Indian APMCs, crop groups, and seasons from April to December 2026?\*

\* \*\*Fact Table Grain (`fct\_daily\_market\_prices`):\*\* One row per \*\*market, commodity, variety, grade, and arrival date\*\* (`market\_sk` + `commodity\_sk` + `variety\_name` + `grade\_name` + `date\_sk`).



\## 2. Star-Schema Architecture



```mermaid

erDiagram

&#x20;   fct\_daily\_market\_prices {

&#x20;       varchar price\_fact\_sk PK

&#x20;       varchar market\_sk FK

&#x20;       varchar commodity\_sk FK

&#x20;       integer date\_sk FK

&#x20;       varchar variety\_name

&#x20;       varchar grade\_name

&#x20;       decimal min\_price\_inr

&#x20;       decimal max\_price\_inr

&#x20;       decimal modal\_price\_inr

&#x20;       decimal price\_spread\_inr

&#x20;   }

&#x20;   dim\_market\_scd2 {

&#x20;       varchar market\_sk PK

&#x20;       varchar market\_code

&#x20;       varchar market\_name

&#x20;       varchar district\_name

&#x20;       varchar state\_name

&#x20;       date valid\_from

&#x20;       date valid\_to

&#x20;       boolean is\_current

&#x20;   }

&#x20;   dim\_commodity {

&#x20;       varchar commodity\_sk PK

&#x20;       integer commodity\_code

&#x20;       varchar commodity\_name

&#x20;       varchar commodity\_group

&#x20;   }

&#x20;   dim\_date {

&#x20;       integer date\_sk PK

&#x20;       date date\_day

&#x20;       integer year\_num

&#x20;       integer month\_num

&#x20;       varchar month\_name

&#x20;       integer day\_of\_month

&#x20;       varchar day\_name

&#x20;       boolean is\_weekend

&#x20;   }

&#x20;   dim\_market\_scd2 ||--o{ fct\_daily\_market\_prices : "market\_sk"

&#x20;   dim\_commodity ||--o{ fct\_daily\_market\_prices : "commodity\_sk"

&#x20;   dim\_date ||--o{ fct\_daily\_market\_prices : "date\_sk"

