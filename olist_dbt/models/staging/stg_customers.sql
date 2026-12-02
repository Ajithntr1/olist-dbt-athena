select
    customer_id,                 -- one id per order
    customer_unique_id,          -- the real person
    customer_zip_code_prefix as zip_prefix,
    customer_city            as city,
    customer_state           as state
from {{ source('olist_raw', 'customers') }}
