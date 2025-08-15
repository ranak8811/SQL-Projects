use walmart_db;

SELECT 
    *
FROM
    walmart;

SELECT DISTINCT
    payment_method
FROM
    walmart;

SELECT 
    payment_method, COUNT(*)
FROM
    walmart
GROUP BY payment_method;

SELECT 
    COUNT(DISTINCT branch)
FROM
    walmart;

-- Solve the business problems

-- Business Problem Q1: Find different payment methods, number of transactions, 
-- and quantity sold by payment method

SELECT 
    payment_method,
    COUNT(*) AS no_payments,
    SUM(quantity) AS no_qty_sold
FROM
    walmart
GROUP BY payment_method;

-- Project Question #2: Identify the highest-rated category in each branch
-- Display the branch, category, and avg rating

SELECT DISTINCT 					-- it shouldn't have distinct because then it will 
									-- consider that branch name for once
    branch, category, AVG(rating)
FROM
    walmart
GROUP BY branch , category;

-- Using CTE method

With category_avg_ratings as (
SELECT 
    branch, category, AVG(rating) AS avg_rating
FROM
    walmart
GROUP BY branch , category),
ranked_categories as (
Select *,
		rank() over (partition by branch order by avg_rating desc) as rnk
    From category_avg_ratings)
    
Select 
	branch, category, avg_rating
    from ranked_categories where rnk = 1;

-- Q3: Identify the busiest day for each branch based on the number of transactions

SELECT 
    date, STR_TO_DATE(date, '%d/%m/%y') AS formated_date
FROM
    walmart;

-- Using CTE

With transaction_per_day as (    
	SELECT 
		branch,
		DAYNAME(STR_TO_DATE(date, '%d/%m/%y')) AS day_name,
		COUNT(*) AS no_transaction
	FROM
		walmart
	GROUP BY 1 , 2),
    
ranked_transaction As (
	Select *,
		rank() over (PARTITION BY branch order by no_transaction desc) as transaction_rnk
	From transaction_per_day)
    
Select * 
from ranked_transaction
where transaction_rnk = 1;


-- Using Sub-query
Select * from
(    
	SELECT 
		branch,
		DAYNAME(STR_TO_DATE(date, '%d/%m/%y')) AS day_name,
		COUNT(*) AS no_transaction,
        rank() over (PARTITION BY branch ORDER BY count(*) desc) as transaction_rnk
	FROM
		walmart
	GROUP BY 1 , 2) as ranked
Where transaction_rnk = 1;


-- Q4: Calculate the total quantity of items sold per payment method

SELECT 
    payment_method, COUNT(*) AS quantity_items
FROM
    walmart
GROUP BY 1;


-- Q5: Determine the average, minimum, and maximum rating of categories for each city

SELECT 
    city,
    category,
    AVG(rating) AS avg_rating,
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating
FROM
    walmart
GROUP BY 1, 2;


-- Q.6
-- Calculate the total profit for each category by considering total_profit as
-- (unit_price * quantity * profit_margin). 
-- List category and total_profit, ordered from highest to lowest profit.

SELECT 
    category,
    SUM(total) AS total_revenue,
    SUM(unit_price * quantity * profit_margin) AS total_profit
FROM
    walmart
GROUP BY 1
ORDER BY 2 DESC;


-- Q.7
-- Determine the most common payment method for each Branch. 
-- Display Branch and the preferred_payment_method.

With all_pay_method_cnt as (
	SELECT 
		branch, payment_method, COUNT(*) AS pay_method_cnt
	FROM
		walmart
	GROUP BY 1, 2),

ranked_pay_method_cnt as (
	Select *,
    rank() over (PARTITION BY branch ORDER BY pay_method_cnt desc) as rnk
    from all_pay_method_cnt)
    
SELECT * 
	from ranked_pay_method_cnt
WHERE rnk = 1;


-- Q.8
-- Categorize sales into 3 group MORNING, AFTERNOON, EVENING 
-- Find out each of the shift and number of invoices

SELECT 
    branch,
    CASE
        WHEN HOUR(TIME(time)) < 12 THEN 'Morning'
        WHEN HOUR(TIME(time)) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS shift,
    COUNT(*) AS num_invoice
FROM
    walmart
GROUP BY 1, 2
ORDER BY 1, 3 DESC;


-- #9 Identify 5 branch with highest decrese ratio in 
-- revevenue compare to last year(current year 2023 and last year 2022)

-- revenue decrese ratio == (last_rev - cr_rev / ls_rev) * 100


SELECT 
    date, STR_TO_DATE(date, '%d/%m/%y') AS formated_date
FROM
    walmart;

With revenue_2022 as (
-- 2022 sales for each branch
SELECT 
    branch, SUM(total) AS revenue
FROM
    walmart
WHERE
    YEAR(STR_TO_DATE(date, '%d/%m/%y')) = 2022
GROUP BY 1),

revenue_2023 as (
-- 2023 sales for each branch
SELECT 
    branch, SUM(total) AS revenue
FROM
    walmart
WHERE
    YEAR(STR_TO_DATE(date, '%d/%m/%y')) = 2023
GROUP BY 1)

Select 
	ls.branch,
    ls.revenue as last_year_revenue,
    cs.revenue as curr_year_revenue,
    round(((ls.revenue - cs.revenue) / ls.revenue) * 100, 2) as revenue_decrese_ratio
    
	from revenue_2022 ls
    join revenue_2023 cs
    on ls.branch = cs.branch
    where ls.revenue > cs.revenue
    ORDER BY 4 DESC
    LIMIT 5;
