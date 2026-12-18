use datawarehouse;

/*
===============================================================================
Date Range Exploration 
===============================================================================
Purpose:
    - To determine the temporal boundaries of key data points.
    - To understand the range of historical data.

SQL Functions Used:
    - MIN(), MAX(), TIMESTAMPDIFF()
===============================================================================
*/

-- Determine the first and last order date and the total duration in months
select
min(order_date) as fisrt_order_date,
max(order_date) as last_order_date,
timestampdiff(month, min(order_date), max(order_date)) as totat_duration
from gold_fact_sales;

-- Find the youngest and oldest customer based on birthdate
SELECT
    MIN(birthdate) AS oldest_birthdate,
    timestampdiff(YEAR, MIN(birthdate), now()) AS oldest_age,
    MAX(birthdate) AS youngest_birthdate,
    timestampdiff(YEAR, MAX(birthdate), now()) AS youngest_age
FROM gold_dim_customers;

