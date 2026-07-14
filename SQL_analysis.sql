create database data_analysis_project;

-- Pizzas which are higher priced compared to average unit price
select distinct pizza_name, unit_price
from pizza_sales_transformed
where unit_price >
				(select avg(unit_price) 
                from pizza_sales_transformed)
order by unit_price desc;

-- Pizzas which are ordered in most expensive order
select pizza_name, quantity, total_price
from pizza_sales_transformed
where order_id = (
				select order_id
                from pizza_sales_transformed
                group by order_id
                order by sum(total_price) desc
                limit 1);

-- Finding most expensive pizza in each category
SELECT DISTINCT p1.pizza_category, p1.pizza_name, p1.unit_price
FROM pizza_sales_transformed p1
INNER JOIN (
    SELECT pizza_category, MAX(unit_price) AS max_price
    FROM pizza_sales_transformed
    GROUP BY pizza_category
) p2 
ON p1.pizza_category = p2.pizza_category 
AND p1.unit_price = p2.max_price;

-- Dates that performed better than daily average revenue
SELECT order_date, SUM(total_price) as daily_revenue
FROM pizza_sales_transformed
GROUP BY order_date
HAVING SUM(total_price) > (
    SELECT AVG(daily_sum) 
    FROM (
        SELECT SUM(total_price) as daily_sum 
        FROM pizza_sales_transformed
        GROUP BY order_date
    ) AS average_table
)
ORDER BY daily_revenue DESC;

-- Peak operational hours
SELECT 
    HOUR(order_time) AS hour_of_day, 
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_pizzas_sold
FROM pizza_sales_transformed
GROUP BY HOUR(order_time)
ORDER BY total_orders DESC;

-- Revenue contribution by pizza size and category
select pizza_category, pizza_size, 
	   sum(quantity) as total_quantity_sold,
       sum(total_price) as total_revenue
from pizza_sales_transformed
group by pizza_category, pizza_size
order by total_revenue desc;

-- Monthly average order value(AOV)
select month(order_date) as order_month,
	   count(distinct order_id) as total_orders,
       sum(total_price) as total_revenue,
       sum(total_price) / count(distinct order_id) as average_order_value
from pizza_sales_transformed
group by month(order_date)
order by order_month asc;


