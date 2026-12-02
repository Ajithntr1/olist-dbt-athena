with orders as (
    select * from {{ ref('stg_orders') }}
),
customers as (
    select customer_id, customer_unique_id from {{ ref('stg_customers') }}
),
items as (
    select order_id,
           count(*)           as item_count,
           sum(price)         as items_revenue,
           sum(freight_value) as freight_total
    from {{ ref('stg_order_items') }}
    group by order_id
),
payments as (
    select order_id, sum(payment_value) as payment_total
    from {{ ref('stg_order_payments') }}
    group by order_id
),
reviews as (
    select order_id, avg(review_score) as avg_review_score
    from {{ ref('stg_order_reviews') }}
    group by order_id
)
select
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.purchased_at,
    cast(o.purchased_at as date)                        as purchase_date,
    o.delivered_at,
    o.estimated_delivery_at,
    coalesce(i.item_count, 0)                           as item_count,
    coalesce(i.items_revenue, 0)                        as items_revenue,
    coalesce(i.freight_total, 0)                        as freight_total,
    p.payment_total,
    r.avg_review_score,
    date_diff('day', o.purchased_at, o.delivered_at)    as delivery_days,
    case when o.delivered_at > o.estimated_delivery_at then true else false end as is_late
from orders o
left join customers c on c.customer_id = o.customer_id
left join items     i on i.order_id    = o.order_id
left join payments  p on p.order_id    = o.order_id
left join reviews   r on r.order_id    = o.order_id
