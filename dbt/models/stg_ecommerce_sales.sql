select
    Order_ID as order_id,
    Customer_ID as customer_id,
    TRY_CONVERT(int,nullif(Quantity,'')) as quantity,
    TRIM(Gender) as gender,
    TRIM(Product_Category) as product_category,
    TRY_CONVERT(decimal(12,6),Unit_Price) as unit_price,
    TRY_CONVERT(decimal(12,6),nullif(Discount_Amount,'')) as discount_amount,
    TRY_CONVERT(decimal(12,6),nullif(Total_Amount,'')) as order_amount_after_discount,
    TRIM(Payment_Method) as payment_method,
    TRIM(Device_Type) as device_type,
    Session_Duration_Minutes as session_duration_mins,
    Pages_Viewed as pages_viewed,
    Is_Returning_Customer as is_returning_customer,
    TRY_CONVERT(int,nullif(Delivery_Time_Days,'')) as delivery_days,
    TRY_CONVERT(int,nullif(Customer_Rating,'')) as customer_rating
from {{ source('ecommerce','ecommerce_sales') }}