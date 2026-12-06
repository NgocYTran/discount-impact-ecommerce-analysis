-- Which decimal precision does Total_Amount need?
-- Lists values that change when rounded to 2 decimals compared with 9 decimals.
-- No rows means 2 decimals lose nothing. Any rows show how much precision the data really carries.

with convert_amt as (
    select
        nullif(trim(Total_Amount), '') as raw_amt,
        try_convert(decimal(12, 2), nullif(trim(Total_Amount), '')) as rounded_amt,
        try_convert(decimal(12, 9), nullif(trim(Total_Amount), '')) as not_rounded_amt
    from {{ source('ecommerce', 'ecommerce_sales') }}
)

select
    raw_amt,
    rounded_amt,
    not_rounded_amt
from convert_amt
where raw_amt is not null
  and rounded_amt <> not_rounded_amt
