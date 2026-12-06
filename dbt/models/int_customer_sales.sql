select
    customer_id,
    count(*) as total_orders,
    sum(order_amount_after_discount) as customer_rev
from {{ ref('stg_ecommerce_sales') }}
group by customer_id