--Sql Retail Sales Analysis 
Create database [Sql_Project_P1]

-- Create TABLE
DROP TABLE IF EXISTS retail_sales;
CREATE TABLE retail_sales
(
    transaction_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(15),
    quantity INT,
    price_per_unit DECIMAL(10,2),
    cogs DECIMAL(10,2),
    total_sale DECIMAL(10,2)
);

SELECT top 10 * FROM retail_sales;

SELECT 
    COUNT(*) 
FROM retail_sales

-- Data Cleaning
SELECT * FROM retail_sales
WHERE transaction_id IS NULL

SELECT * FROM retail_sales
WHERE sale_date IS NULL

SELECT * FROM retail_sales
WHERE sale_time IS NULL

SELECT * FROM retail_sales
WHERE 
    transaction_id IS NULL
    OR
    sale_date IS NULL
    OR 
    sale_time IS NULL
    OR
    gender IS NULL
    OR
    category IS NULL
    OR
    quantity IS NULL
    OR
    cogs IS NULL
    OR
    total_sale IS NULL;

    DELETE FROM retail_sales
WHERE 
    transaction_id IS NULL
    OR
    sale_date IS NULL
    OR 
    sale_time IS NULL
    OR
    gender IS NULL
    OR
    category IS NULL
    OR
    quantity IS NULL
    OR
    cogs IS NULL
    OR
    total_sale IS NULL;

    -- Data Exploration

-- How many sales we have?
SELECT COUNT(*) as total_sale FROM retail_sales


-- How many uniuque customers we have ?

SELECT COUNT(DISTINCT customer_id) as total_sale FROM retail_sales

SELECT DISTINCT category FROM retail_sales

-- Data Analysis & Business Key Problems & Answers

-- My Analysis & Findings
-- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05
-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-2022
-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.
-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales 
-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.
-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <=12, Afternoon Between 12 & 17, Evening >17)

--Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05'
select * from [dbo].[retail_sales]
where sale_date='2022-11-05';

-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing'
--and the quantity sold is more than 4 in the month of Nov-2022
select * from [dbo].[retail_sales]
where category='Clothing'
and quantity >=4
and year(sale_date)='2022' and MONTH(sale_date)='11';

-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.

select Category,SUM(total_sale) as Total_Sales,COUNT(*) as total_orders from [dbo].[retail_sales]
group by category;

-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
select AVG(age) as Avg_age from [dbo].[retail_sales]
where category='Beauty';

-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
select * from [dbo].[retail_sales]
where total_sale > 1000;


-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.
select Category, Gender,COUNT(transaction_id)as Total_Transactions from [dbo].[retail_sales]
group by Gender,category
order by Total_Transactions asc;

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
SELECT 
    [year],
    [month],
    avg_sale
FROM
(
    SELECT 
        YEAR(sale_date)  AS [year],
        MONTH(sale_date) AS [month],
        AVG(total_sale)  AS avg_sale,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS rnk
    FROM retail_sales
    GROUP BY 
        YEAR(sale_date),
        MONTH(sale_date)
) t1
WHERE rnk = 1;


-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales 

SELECT top 5 Customer_id,SUM(Total_sale) as Total_sales FROM [dbo].[retail_sales]
group by customer_id
order by Customer_id;

WITH cte AS
(
    SELECT 
        customer_id,
        SUM(total_sale) AS total_sales,
        ROW_NUMBER() OVER (ORDER BY SUM(total_sale) DESC) AS rnk
    FROM [dbo].[retail_sales]
    GROUP BY customer_id
)
SELECT 
    customer_id,
    total_sales
FROM cte
WHERE customer_id <= 5
ORDER BY customer_id ASC;

-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.

select category,COUNT( Distinct  customer_id) as cnt_unique_cs from [dbo].[retail_sales]
group by category;


-- Q.10 Write a SQL query to create each shift and number of orders 
--(Example Morning <=12, Afternoon Between 12 & 17, Evening >17)

WITH hourly_sale AS
(
    SELECT *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT 
    shift,
    COUNT(*) AS total_orders
FROM hourly_sale
GROUP BY shift;

select *,
 DATEPART(hour,sale_time)
from retail_sales
-- End of project