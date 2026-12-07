select order_item_key
from {{ ref('fct_order_items') }}
where item_total < 0
