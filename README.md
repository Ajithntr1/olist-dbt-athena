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
26 dbt tests: unique and not_null on every primary key, `relationships` (fct to dim) and `accepted_values` on order status.

## Design decisions
- `customer_id` in Olist is one id per order, so the customer dimension is keyed on `customer_unique_id`.
- Order items, payments and reviews are aggregated to order grain before joining, to avoid row fan-out.
- `review_id` is not unique in the source data, so it is tested for presence only.

## Example insight
Late deliveries (delivered after the estimated date) are 8.1% of delivered orders
(7,826 of 96,478) but average a review score of 2.57, versus 4.29 for on-time orders,
a gap of 1.72 points.

```sql
select is_late, count(*) as orders, round(avg(avg_review_score), 2) as avg_score
from analytics_dev.fct_orders
where order_status = 'delivered'
group by 1;
```

Caveat: this shows correlation, not causation. Late orders may also differ by region or category.

## Run it
1. Create an S3 bucket and a Glue database `olist_raw`, then crawl the Parquet files.
2. Copy `olist_dbt/profiles.yml.example` to `profiles.yml` and set your bucket.
3. `pip install dbt-core dbt-athena-community`, then `dbt build`.

## Roadmap
`dim_products`, incremental models, `dbt_utils` tests, GitHub Actions CI.
