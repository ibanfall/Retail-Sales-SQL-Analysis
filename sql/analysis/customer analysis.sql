-- sales analysis by gender
SELECT 
  gender, 
  FORMAT("%'.2f", SUM(sales_amount)) AS sales,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(SUM(sales_amount), SUM(SUM(sales_amount)) OVER())) AS pct_of_sales,
  FORMAT("%'.2f", SUM(profit)) AS profit,
  FORMAT("%'.2f", AVG(sales_amount)) AS avg_order_value  
FROM `retail.sales_clean`
WHERE quantity_status = 'Valid'
GROUP BY gender
ORDER BY sales;

-- age distribution check
SELECT age, COUNT(age) as age_distribution
FROM `retail.sales_clean`
WHERE age_status = 'Valid'
GROUP BY age
ORDER BY age;

-- sales analysis by age groups
WITH customer_age AS (
  SELECT
    sales_amount,
    profit,
    CASE
      WHEN age BETWEEN 18 AND 24 THEN '18-24'
      WHEN age BETWEEN 25 AND 34 THEN '25-34'      
      WHEN age BETWEEN 35 AND 44 THEN '35-44'
      WHEN age BETWEEN 45 AND 54 THEN '45-54'
      WHEN age >= 55 THEN '55+' 
      ELSE 'Unknown'
    END AS age_groups    
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid' and age_status = 'Valid'  
)
SELECT 
  age_groups,
  COUNT(*) AS order_count,  
  FORMAT("%'.2f", SUM(sales_amount)) AS sales,  
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER ())) AS pct_of_total,
  FORMAT("%'.2f", SUM(profit)) AS profit,
  FORMAT("%'.2f", AVG(sales_amount)) AS average_order_value  
FROM customer_age
GROUP BY age_groups
ORDER BY age_groups;


-- repeat buyer analysis
WITH customer_orders AS (
  SELECT 
    customer_id,
    COUNT(DISTINCT order_id) as orders
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY customer_id   
)
SELECT
  COUNT(customer_id) AS total_customers,
  COUNTIF(orders >= 2) AS repeat_buyers,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(COUNTIF(orders >= 2), COUNT(*))) AS repeat_buyer_share
FROM customer_orders