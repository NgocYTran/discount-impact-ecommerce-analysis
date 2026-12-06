with discount_check as(
    select
        product_category, quantity, unit_price, order_amount_after_discount,
        case
            when discount_amount > 0 then 'discounted'
            when discount_amount = 0 then 'full_price'
            else 'unknown'
        end as discount_status
    from {{ ref('stg_ecommerce_sales') }}
)
select count(*) as order_count,
    avg(cast(quantity as decimal(12,2))) as avg_units_per_order,
    avg(unit_price*quantity) as avg_order_value_before_discount,
    avg(order_amount_after_discount) as avg_order_value_after_discount,
    product_category,
    discount_status
from discount_check
group by product_category,discount_status
;