CREATE MATERIALIZED VIEW city_wise_sales_gold
AS
SELECT city, sum(total_amount) as total_sales
from 
orders_silver o join customers_silver c 
on o.customer_id = c.customer_id
group by city;