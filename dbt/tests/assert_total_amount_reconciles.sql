-- Recorded amount should equal unit_price * quantity - discount_amount.
-- Returns the orders where it does not (more than 0.01 TRY apart).
-- Severity is warn: mismatches are reported, not hidden, but don't block the build.

{{ config(severity = 'warn') }}

select
    order_id,
    unit_price,
    quantity,
    discount_amount,
    order_amount_after_discount,
    unit_price * quantity - discount_amount as expected_amount,
    order_amount_after_discount - (unit_price * quantity - discount_amount) as difference
from {{ ref('stg_ecommerce_sales') }}
where unit_price is not null
  and quantity is not null
  and discount_amount is not null
  and order_amount_after_discount is not null
  and abs(order_amount_after_discount - (unit_price * quantity - discount_amount)) > 0.01
