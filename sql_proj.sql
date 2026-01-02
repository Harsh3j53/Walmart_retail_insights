use walmart;

Select * From walmartsales;

SHOW COLUMNS FROM walmartsales;

#used this query to modify the column names#
ALTER TABLE walmartsales 
CHANGE COLUMN `Customer ID` Customer_ID int;

Select 'Customer type' From walmartsales;


# Task 1 #
# Identifying the Top Branch by Sales Growth Rate #

Select branch, monthname(STR_TO_DATE(date, '%d-%m-%Y')) AS MonthName, sum(total) as Monthly_Sales FROM walmartsales
group by branch, month(STR_TO_DATE(date, '%d-%m-%Y')), MonthName
order by branch, month(STR_TO_DATE(date, '%d-%m-%Y'));

SELECT 
    branch,
    SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'January' THEN Total END) AS Jan_sales,
    SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'February' THEN Total END) AS Feb_sales,
    SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'March' THEN Total END) AS Mar_sales,
    ROUND(((SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'February' THEN Total END) -
            SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'January' THEN Total END))
           / SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'January' THEN Total END)) * 100, 2) AS Jan_Feb_Growth,
    ROUND(((SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'March' THEN Total END) -
            SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'February' THEN Total END))
           / SUM(CASE WHEN MONTHNAME(STR_TO_DATE(Date, '%d-%m-%Y')) = 'February' THEN Total END)) * 100, 2) AS Feb_Mar_Growth
FROM walmartsales
GROUP BY Branch
ORDER BY Branch;


#task 2 #  
#Finding the Most Profitable Product Line for Each Branch #


Select branch, product_line, total_profit 
from (
Select branch, product_line, sum(gross_income) as total_Profit,
ROW_NUMBER() OVER (PARTITION BY Branch ORDER BY SUM(gross_income) DESC) AS rn
from walmartsales
group by branch, product_line)
as ranks
where rn<= 2
order by branch, total_profit desc;


# task 3 #
# Analyzing Customer Segmentation Based on Spending #

Select Customer_ID, round(sum(total),2) as Total_spending,
case
when sum(total) > 22000 then 'high'
when sum(total) between 20000 and 22000 then 'medium'
else 'low'
end as Spending_segments
from walmartsales
group by Customer_ID
order by Customer_ID;


# task4 #
# Detecting Anomalies in Sales Transactions #

SELECT 
    Invoice_ID,
    Product_line,
    Total
FROM walmartsales w
WHERE Total > 3 * (
        SELECT AVG(Total) 
        FROM walmartsales 
        WHERE Product_line = w.Product_line
    )
   OR Total < 0.1 * (
        SELECT AVG(Total) 
        FROM walmartsales 
        WHERE Product_line = w.Product_line
    )
    order by total;


# task 5 #
# Walmart needs to determine the most popular payment method in each city to tailor marketing strategies #  
 
SELECT City, Payment, payment_count
FROM (
    SELECT 
        City,
        Payment,
        COUNT(*) AS payment_count,
        ROW_NUMBER() OVER (PARTITION BY City ORDER BY COUNT(*) DESC) AS rn
    FROM walmartsales
    GROUP BY City, Payment
) ranked
WHERE rn = 1;

# Task 6 # 
# Monthly Sales Distribution by Gender # 

SELECT 
	Gender,
    MONTHNAME(STR_TO_DATE(date, '%d-%m-%Y')) AS month,
    ROUND(SUM(Total),2) AS total_sales
FROM walmartsales
GROUP BY Gender, 
MONTH(STR_TO_DATE(date, '%d-%m-%Y')),
MONTHNAME(STR_TO_DATE(date, '%d-%m-%Y'))
ORDER BY Gender, MONTH(STR_TO_DATE(date, '%d-%m-%Y'));

# Task 7 # 
# Best Product Line by Customer Type #

SELECT 
    customer_type, 
    product_line, 
    COUNT(product_line) AS countof,
    round(SUM(total),2) AS total_sales
FROM walmartsales
GROUP BY customer_type, product_line
ORDER BY customer_type, total_sales DESC;

# Task 8 # 
# Identifying Repeat Customers #

SELECT DISTINCT a.Customer_ID
FROM (
  SELECT Customer_ID, STR_TO_DATE(date, '%d-%m-%Y') AS dt
  FROM walmartsales
) a
JOIN (
  SELECT Customer_ID, STR_TO_DATE(date, '%d-%m-%Y') AS dt
  FROM walmartsales
) b
  ON a.Customer_ID = b.Customer_ID
 AND b.dt > a.dt
 AND DATEDIFF(b.dt, a.dt) BETWEEN 1 AND 30
ORDER BY a.Customer_ID;

# Task 9 #
# Finding Top 5 Customers by Sales Volume #

SELECT 
    Customer_ID,
    round(SUM(Total),2) AS total_revenue
FROM walmartsales
GROUP BY Customer_ID
ORDER BY total_revenue DESC
LIMIT 5;

 # Task 10 # 
 # Analyzing Sales Trends by Day of the Week #

SELECT 
    DAYNAME(STR_TO_DATE(date, '%d-%m-%Y')) AS day_of_week,
    ROUND(SUM(Total), 2) AS total_sales
FROM walmartsales
GROUP BY day_of_week, DAYOFWEEK(STR_TO_DATE(date, '%d-%m-%Y'))
ORDER BY DAYOFWEEK(STR_TO_DATE(date, '%d-%m-%Y'));








