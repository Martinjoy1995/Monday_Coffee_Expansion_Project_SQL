--Monday Coffee Data Analysis

SELECT * FROM city;
SELECT * FROM customers;
SELECT* FROM products;
SELECT * FROM sales;

--Reports & Data Analysis

--1.Coffee Consumers Count
--How many people in each city are estimated to consume coffee, given that 25% of the population does?

SELECT
	city_name,
	ROUND(population*0.25/100000,2) as coffee_consumers_in_lakhs
FROM city
ORDER BY 2 DESC;



2--Total Revenue from Coffee Sales
--What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?

SELECT 
	c.city_name,SUM(s.total) as total_revenue_in_2023_quarter_4
FROM sales as s
JOIN customers as cst ON s.customer_id=cst.customer_id
JOIN city as c ON cst.city_id=c.city_id
WHERE EXTRACT(YEAR FROM sale_date)=2023 
		AND
	EXTRACT(QUARTER FROM sale_date)=4
GROUP BY 1
ORDER BY 2 DESC;




--3.Sales Count for Each Product
--How many units of each coffee product have been sold?

SELECT 
	product_name, 
	COUNT(sale_id) AS sales
FROM products AS p
LEFT JOIN sales AS s 
ON p.product_id=s.product_id
GROUP BY 1
ORDER BY 2 DESC;



--4. Average Sales Amount per City
--What is the average sales amount per customer in each city?


SELECT 
c.city_name,
SUM(s.total) AS Total_Revenue, 
COUNT(DISTINCT s.customer_id) AS No_of_Customers,
ROUND(SUM(s.total)::numeric/COUNT(distinct s.customer_id)::numeric,2) AS Average_sales
FROM city AS c
LEFT JOIN customers AS cst
ON c.city_id=cst.city_id
LEFT JOIN sales AS s
ON cst.customer_id=s.customer_id
GROUP BY 1
ORDER BY 2 DESC



--5.City Population and Coffee Consumers
--Provide a list of cities along with their populations and estimated coffee consumers.

SELECT city_name,
population,
COUNT(DISTINCT cst.customer_id) AS coffee_consumers
FROM CITY AS c
JOIN customers AS cst
ON c.city_id= cst.city_id
JOIN sales AS s
ON cst. customer_id=s.customer_id
GROUP BY 1,2
ORDER BY 3 DESC






--6.Top Selling Products by City
--What are the top 3 selling products in each city based on sales volume?
SELECT * FROM(
SELECT  
	c.city_name ,
	p.product_name,
	COUNT(s.sale_id) AS total_sales,
	DENSE_RANK() OVER ( PARTITION BY  c.city_name ORDER BY COUNT(s.sale_id) DESC) as ranking
FROM city AS c
JOIN customers AS cst
ON c.city_id=cst.city_id
JOIN sales AS s
ON cst.customer_id=s.customer_id
JOIN products AS p
ON s.product_id=p.product_id
GROUP BY 1,2
) as t1
WHERE ranking<=3




--7.Customer Segmentation by City
--How many unique customers are there in each city who have purchased coffee products?

SELECT 
	c.city_name,
	COUNT(DISTINCT s.customer_id) AS unique_customers
FROM city AS c
JOIN customers AS cst
ON c.city_id=cst.city_id
JOIN sales AS s
ON cst.customer_id=s.customer_id
WHERE s.product_id between 1 AND 14
GROUP BY 1




--8.Average Sale vs Rent
--Find each city and their average sale per customer and avg rent per customer

SELECT city_name,
	COUNT(DISTINCT cst.customer_id) as no_of_customers,
	ROUND(SUM(s.total)::numeric/COUNT(DISTINCT cst.customer_id),2) as Average_sales_per_customer,
	ROUND(c.estimated_rent::numeric/COUNT(DISTINCT cst.customer_id),2) as Average_rent_per_customer

FROM city AS c
JOIN customers AS cst
ON c.city_id=cst.city_id
JOIN sales AS s
ON cst.customer_id=s.customer_id
GROUP BY 1,c.estimated_rent



--9.Monthly Sales Growth
--Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly) in different cities.



WITH monthly_data
AS
(
SELECT
	c.city_name,
	EXTRACT(YEAR FROM s.sale_date) as year,
	EXTRACT(MONTH FROM s.sale_date) as month,
	TO_CHAR(s.sale_date,'month') as month_name,
	SUM(s.total) as monthly_sale
FROM city AS c
JOIN customers AS cst
ON c.city_id=cst.city_id
JOIN sales AS s
ON cst.customer_id=s.customer_id
GROUP BY 1,2,3,4
ORDER BY 1,2,3
)

SELECT 
	city_name,
	year,
	month_name,
	monthly_sale,
	previous_sale,
	ROUND((monthly_sale::numeric-previous_sale::numeric)*100/NULLIF(previous_sale::numeric,0),2) as percentage_growth
FROM
(
SELECT 
	city_name,
	year,
	month,
	month_name,
	monthly_sale,
	LAG(monthly_sale) OVER(PARTITION BY city_name ORDER BY year,month ) as previous_sale
	FROM 
	monthly_data
)
ORDER BY 1,2,month
	

--10Market Potential Analysis
--Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer


SELECT
	city_name,
	total_sales,
	total_rent,
	no_of_customers,
	ROUND(estimated_coffee_consumer::numeric/100000,2) as coffee_consumers_in_millions,
	ROUND((total_sales/no_of_customers)::numeric,2) as revenue_per_customer,
	ROUND((total_rent/no_of_customers)::numeric,2) as rent_per_customer
FROM
(

SELECT city_name,
	SUM(s.total) AS total_sales,
	c.estimated_rent as total_rent,
	COUNT(DISTINCT cst.customer_id) as no_of_customers,
	ROUND(population::numeric*0.25,2) as estimated_coffee_consumer

FROM city AS c
JOIN customers AS cst
ON c.city_id=cst.city_id
JOIN sales AS s
ON cst.customer_id=s.customer_id
GROUP BY 1,3,population
ORDER BY 2 DESC
)

/*
Recommendations
After analyzing the data, the recommended top three cities for new store openings are:

City 1: Pune

Average rent per customer is very low.
Highest total revenue.
Average sales per customer is also high.
City 2: Delhi

Highest estimated coffee consumers at 7.7 million.
Highest total number of customers, which is 68.
Average rent per customer is 330 (still under 500).
City 3: Jaipur

Highest number of customers, which is 69.
Average rent per customer is very low at 156.
Average sales per customer is better at 11.6k.

