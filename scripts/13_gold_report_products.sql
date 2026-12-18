use datawarehouse;

/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
-- =============================================================================
-- Create Report: gold_report_products
-- =============================================================================


drop view if exists gold_report_products;

create view gold_report_products as
with base_query as (
select
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost,
s.sales_value,
s.order_number,
s.quantity,
s.customer_key,
s.order_date
from gold_fact_sales as s
left join gold_dim_products as p
on s.product_key = p.product_key
where order_date is not null
), product_aggregation as (
select
product_key,
product_name,
category,
subcategory,
cost,
count(distinct order_number) as total_order,
sum(sales_value) as total_sales,
sum(quantity) as total_quantity,
count(distinct customer_key) as total_customers,
max(order_date) as last_order_date,
timestampdiff(month, min(order_date), max(order_date)) as life_span
from base_query
group by product_key, product_name, category, subcategory, cost
)
select
product_key,
product_name,
category,
subcategory,
cost,
case
		when total_sales > 50000 then 'High-Performer'
		when total_sales >= 10000 then 'Mid-Range'
		else 'Low-Performer'
end as product_segment,
total_order,
total_sales,
total_quantity,
total_customers,
-- last_order_date,
life_span,
timestampdiff(month, last_order_date, now()) as recency,
case when total_sales = 0 then 0
		else round((total_sales / total_order), 0)
end as avg_order_revenue,
	case when life_span = 0 then total_sales
		else round((total_sales / life_span), 0)
end as avg_monthly_revenue
from product_aggregation
;