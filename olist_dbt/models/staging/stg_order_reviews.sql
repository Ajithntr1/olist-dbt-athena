select
    review_id,
    order_id,
    review_score,
    cast(review_creation_date  as timestamp) as review_created_at,
    cast(review_answer_timestamp as timestamp) as review_answered_at
from {{ source('olist_raw', 'order_reviews') }}
