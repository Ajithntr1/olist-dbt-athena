# Olist Analytics Engineering: dbt + AWS Athena

Analytics engineering pipeline on the Olist Brazilian e-commerce dataset (~100k orders).

## Architecture
```
Kaggle CSV -> Parquet (DuckDB) -> S3 -> Glue Crawler -> Athena -> dbt -> marts
```
| Layer | Tool |
|---|---|
| Storage | S3 (Parquet) |
| Catalog | AWS Glue Data Catalog |
| Query engine | Amazon Athena |
| Transformation | dbt-core + dbt-athena |

## Models
- **staging** (views): 1:1 with raw tables, renamed and typed. No business logic.
- **marts** (tables, Parquet in S3):
  - `fct_orders`: **one row per order** (revenue, payment total, review score, delivery days, late flag)
  - `dim_customers`: **one row per customer_unique_id**

## Data quality
36 dbt tests: unique and not_null on every primary key, `relationships` (fct to dim) and `accepted_values` on order status.

## Design decisions
- `customer_id` in Olist is one id per order, so the customer dimension is keyed on `customer_unique_id`.
- Order items, payments and reviews are aggregated to order grain before joining, to avoid row fan-out.
- `review_id` is not unique in the source data, so it is tested for presence only.

## Run it
1. Create an S3 bucket and a Glue database `olist_raw`, then crawl the Parquet files.
2. Copy `olist_dbt/profiles.yml.example` to `profiles.yml` and set your bucket.
3. `pip install dbt-core dbt-athena-community`, then `dbt build`.

## Roadmap
`dim_products`, incremental models, `dbt_utils` tests, GitHub Actions CI.
