use datawarehouse;

/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
===============================================================================
*/
-- Which categories contribute the most to overall sales?
with category_sale as (
select
p.category,
sum(sales_value) as category_total_sale
from gold_fact_sales s
left join gold_dim_products p
on s.product_key = p.product_key
group by p.category
)
select
category,
category_total_sale,
-- sum(category_total_sale) over () as total_sale,
concat(round((category_total_sale / sum(category_total_sale) over ()) * 100, 2), ' ', '%') as contribution_sales
from category_sale
order by category_total_sale desc
;