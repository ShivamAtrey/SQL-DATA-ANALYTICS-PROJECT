use datawarehouse;

/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.

SQL Functions Used:
    - Date Functions: DATE_FORMAT() FORMAT()
    - Aggregate Functions: SUM(), COUNT(), AVG()
===============================================================================
*/

-- Analyse sales performance over time
-- Quick Date Functions
select
year(order_date) as order_year,
month(order_date) as order_month,
sum(sales_value) as total_sales,
count(distinct customer_key) as totat_customer,
sum(quantity) as totat_quantity
from gold_fact_sales
where order_date is not null
group by order_year, order_month
;


-- DATE_FORMAT()
select
date_format(order_date, '%Y-%b') as format_order_date,
sum(sales_value) as total_sales,
count(distinct customer_key) as totat_customer,
sum(quantity) as totat_quantity
from gold_fact_sales
where order_date is not null
group by format_order_date
;
