# Olist Analytics Engineering: dbt + AWS Athena

![dbt CI](https://github.com/Ajithntr1/olist-dbt-athena/actions/workflows/ci.yml/badge.svg)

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
| CI | GitHub Actions |

## Models
- **staging** (views): 1:1 with raw tables, renamed and typed. No business logic.
- **marts** (tables, Parquet in S3):
  - `fct_orders`: **one row per order** (revenue, payment total, review score, delivery days, late flag)
  - `dim_customers`: **one row per customer_unique_id**
  - `dim_products`: **one row per product**, with English category name
  - `fct_order_items`: **one row per order item**, for revenue by product and seller
  - `fct_orders_monthly`: incremental, partitioned by month (`insert_overwrite`)

## Data quality
34 dbt tests: unique and not_null on every primary key, `relationships` (fct to dim), `accepted_values` on order status, `dbt_utils.accepted_range` on review scores (1 to 5) and a singular test on item totals.

## CI

Every pull request to `main` runs `dbt build` on GitHub Actions against Athena:
- Builds all models and runs all tests in an isolated schema (`analytics_ci_pr<N>`)
- Drops the schema afterwards; an S3 lifecycle rule expires leftover files after 1 day
- Merging is blocked unless the check passes (branch ruleset on `main`)

## Design decisions
- `customer_id` in Olist is one id per order, so the customer dimension is keyed on `customer_unique_id`.
- Order items, payments and reviews are aggregated to order grain before joining, to avoid row fan-out.
- `review_id` is not unique in the source data, so it is tested for presence only.
- With `insert_overwrite`, the incremental filter must start on a partition boundary. A mid-month cutoff rewrote one partition with partial data and lost 12 rows. I found it by reconciling against `fct_orders`, fixed the filter, and added a test that compares both tables.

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

## More insights
- 99,441 orders came from 96,096 distinct customers, so about 3,345 orders were repeat purchases.
- `watches_gifts` sells about 5,900 items but ranks 2nd in revenue (about $199 per item); `bed_bath_table` sells the most items (about 11,000) but ranks 3rd (about $93 per item).

## Run it
1. Create an S3 bucket and a Glue database `olist_raw`, then crawl the Parquet files.
2. Copy `olist_dbt/profiles.yml.example` to `profiles.yml` and set your bucket.
3. `pip install dbt-core dbt-athena-community`, then `dbt build`.
4. For CI, add `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` as GitHub repository secrets.

## Roadmap
Done: incremental models, GitHub Actions CI. Next: scheduled runs, Airflow orchestration.
