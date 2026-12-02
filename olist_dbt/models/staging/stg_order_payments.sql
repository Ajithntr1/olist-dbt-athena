select
    order_id || '-' || cast(payment_sequential as varchar) as payment_key,
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    cast(payment_value as double) as payment_value
from {{ source('olist_raw', 'order_payments') }}
