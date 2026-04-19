CREATE STREAMING TABLE customers_bronze
AS
select *,
_metadata.file_name as filename,
current_timestamp() as load_time
from cloud_files("abfss://retail@demos999.dfs.core.windows.net/landing/customers",
                "csv",
                map("cloudFiles.inferColumnTypes","True"));
-- from cloud_files("abfss://retaildb@demo999.dfs.core.windows.net/input/customers",
--                 "csv",
--                 map("cloudFiles.inferColumnTypes","True"));



CREATE STREAMING TABLE customers_silver_cleaned
(
  CONSTRAINT valid_customer EXPECT (customer_id is NOT NULL) ON VIOLATION DROP ROW
)
AS SELECT 
customerid as customer_id,
customername as customer_name,
address as city,
dateofbirth as dob,
registrationdate as customer_since,
filename as file_name,
load_time
FROM STREAM (customers_bronze);



CREATE STREAMING TABLE customers_silver;

APPLY CHANGES INTO customers_silver
from STREAM (customers_silver_cleaned)
keys(customer_id) 
sequence by load_time
stored as scd type 2;
