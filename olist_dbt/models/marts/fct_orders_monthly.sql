{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    partitioned_by=['purchase_month'],
    format='parquet'
) }}

select
    order_id,
    customer_unique_id,
    order_status,
    purchased_at,
    items_revenue,
    avg_review_score,
    date_format(purchased_at, '%Y-%m') as purchase_month   -- partition column LAST
from {{ ref('fct_orders') }}
{% if is_incremental() %}
-- start on the 1st of a month so each overwritten partition is rebuilt completely
where purchased_at >= (
    select date_trunc('month', date_add('month', -1, max(purchased_at))) from {{ this }}
)
{% endif %}
