-- monthly trend
WITH monthly AS (
  SELECT
    EXTRACT(MONTH FROM order_date) AS month_num,
    FORMAT_DATE('%B', order_date) AS month_name,
    COUNT(DISTINCT order_id) AS orders,
    SUM(sales_amount) AS sales,
    SUM(profit) AS profit
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY month_num, month_name
)
SELECT
  month_name,
  orders,
  RANK() OVER (ORDER BY sales DESC) AS sales_rank,
  FORMAT("%'.2f", sales) AS sales,
  RANK() OVER (ORDER BY profit DESC) AS profit_rank,
  FORMAT("%'.2f", profit) AS profit,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(profit, sales)) AS profit_margin,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(sales, SUM(sales) OVER ())) AS pct_of_total_sales
FROM monthly
ORDER BY month_num;

-- yearly trend
WITH yearly AS (
  SELECT
    EXTRACT(YEAR FROM order_date) AS year,    
    COUNT(DISTINCT order_id) AS orders,
    SUM(sales_amount) AS sales,
    SUM(profit) AS profit
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY year
),
with_prev AS (
  SELECT
    *,
    LAG(sales) OVER (ORDER BY year) AS prev_sales,
    LAG(profit) OVER (ORDER BY year) AS prev_profit
  FROM yearly
)
SELECT
  year,  
  orders,
  FORMAT("%'.2f", sales) AS sales,
  FORMAT("%'.2f", profit) AS profit,
  FORMAT('%.2f%%', 100 * profit / sales) AS profit_margin,
  IF(prev_sales IS NULL, 'N/A',
     FORMAT('%.2f%%', 100 * (sales - prev_sales) / prev_sales)) AS sales_yoy_growth,
  IF(prev_profit IS NULL, 'N/A',
     FORMAT('%.2f%%', 100 * (profit - prev_profit) / prev_profit)) AS profit_yoy_growth
FROM with_prev
ORDER BY year;
