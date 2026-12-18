use datawarehouse;


/*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.

SQL Functions Used:
    - LAG(): Accesses data from previous rows.
    - AVG() OVER(): Computes average values within partitions.
    - CASE: Defines conditional logic for trend analysis.
===============================================================================
*/

/* Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales */


with yearly_product_sales as (
select
year(s.order_date) as order_year,
p.product_name,
sum(s.sales_value) as current_sales
from gold_fact_sales s
left join gold_dim_products p
on s.product_key = p.product_key
where s.order_date is not null
group by order_year, p.product_name
)

select
order_year,
product_name,
current_sales,
-- round(avg(current_sales) over (partition by product_name), 0) as avg_sales,
-- current_sales - round(avg(current_sales) over (partition by product_name), 0) as diff_avg_sales,
case when current_sales - round(avg(current_sales) over (partition by product_name), 0) > 0 then 'Above Avg'
	 when current_sales - round(avg(current_sales) over (partition by product_name), 0) < 0 then 'Below Avg'
     else 'Avg'
end as Avg_status,
-- lag(current_sales) over (partition by product_name order by order_year) as previous_year_sales,
-- current_sales - lag(current_sales) over (partition by product_name order by order_year) as diff_previous_year_sales,
case when current_sales - lag(current_sales) over (partition by product_name order by order_year) > 0 then 'Sale Increased'
	 when current_sales - lag(current_sales) over (partition by product_name order by order_year) < 0 then 'Sale Decreased'
	 when lag(current_sales) over (partition by product_name order by order_year) is null then 'No previous year data'
     else 'No change in Sales'
end as yearly_sales_performance_remarks
from yearly_product_sales;
