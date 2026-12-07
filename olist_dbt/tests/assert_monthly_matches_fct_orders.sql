with src as (
    select date_format(purchased_at, '%Y-%m') as m, count(*) as n
    from {{ ref('fct_orders') }}
    group by 1
),
inc as (
    select purchase_month as m, count(*) as n
    from {{ ref('fct_orders_monthly') }}
    group by 1
)
select src.m, src.n as source_orders, coalesce(inc.n, 0) as incremental_orders
from src
left join inc on inc.m = src.m
where src.n <> coalesce(inc.n, 0)
