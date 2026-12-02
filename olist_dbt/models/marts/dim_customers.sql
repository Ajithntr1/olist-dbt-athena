with customers as (
    select * from {{ ref('stg_customers') }}
),
orders as (
    select order_id, customer_id, purchased_at from {{ ref('stg_orders') }}
)
select
    c.customer_unique_id,
    max_by(c.city,  o.purchased_at) as city,
    max_by(c.state, o.purchased_at) as state,
    min(o.purchased_at)             as first_order_at,
    max(o.purchased_at)             as last_order_at,
    count(distinct o.order_id)      as order_count
from customers c
left join orders o on o.customer_id = c.customer_id
group by c.customer_unique_id
