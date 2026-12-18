use datawarehouse;


/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - To calculate running totals or moving averages for key metrics.
    - To track performance over time cumulatively.
    - Useful for growth analysis or identifying long-term trends.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
===============================================================================
*/

-- Calculate the total sales per month 
-- and the running total of sales over time 


select
format_order_date,
total_sales,
sum(total_sales) over (order by format_order_date) as running_total
-- , round(avg(total_sales) over (order by format_order_date), 0) as running_avg
from (
select
date_format(order_date, '%Y-%b') as format_order_date,
sum(sales_value) as total_sales
from gold_fact_sales
where order_date is not null
group by format_order_date
) t;