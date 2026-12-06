-- Discounted vs full-price orders within each product category.
-- Used to check Finding #2 (discounts go to orders that are already large) by category.

select
    product_category,
    discount_status,
    order_count,
    avg_units_per_order,
    avg_order_value_before_discount,
    avg_order_value_after_discount
from {{ ref('mart_category_discount_sales') }}
order by product_category, discount_status
