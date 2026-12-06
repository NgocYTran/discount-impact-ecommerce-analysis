-- The mart must have one row per product_category + discount_status.
-- Returns any combination that appears more than once.

select
    product_category,
    discount_status,
    count(*) as row_count
from {{ ref('mart_category_discount_sales') }}
group by product_category, discount_status
having count(*) > 1
