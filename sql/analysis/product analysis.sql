-- product category performance analysis
WITH category_perf AS (
  SELECT
    product_category AS category,
    SUM(sales_amount) AS sales,
    SUM(profit) AS profit
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY category
)
SELECT
  category,
  RANK() OVER (ORDER BY sales DESC) AS sales_rank,  
  FORMAT("%'.2f", sales) AS sales,
  RANK() OVER (ORDER BY profit DESC) AS profit_rank, 
  FORMAT("%'.2f", profit) AS profit,
  RANK() OVER (ORDER BY SAFE_DIVIDE(profit, sales) DESC) AS margin_rank,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(profit, sales)) AS profit_margin,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(sales, SUM(sales) OVER ())) AS pct_of_total_sales,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(profit, SUM(profit) OVER ())) AS pct_of_total_profit
FROM category_perf
ORDER BY sales_rank;



-- regional performance analysis
WITH regional_perf AS (
  SELECT
    region,
    SUM(sales_amount) AS sales,
    SUM(profit) AS profit
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY region
)
SELECT
  region,
  RANK() OVER (ORDER BY sales DESC) AS sales_rank,
  FORMAT("%'.2f", sales) AS sales,
  RANK() OVER (ORDER BY profit DESC) AS profit_rank,
  FORMAT("%'.2f", profit) AS profit,
  RANK() OVER (ORDER BY SAFE_DIVIDE(profit, sales) DESC) AS margin_rank,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(profit, sales)) AS profit_margin,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(sales, SUM(sales) OVER ())) AS pct_of_total_sales,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(profit, SUM(profit) OVER ())) AS pct_of_total_profit
FROM regional_perf
ORDER BY sales_rank;



-- top 3 products per region
WITH product_region AS (
  SELECT
    product_name AS product,
    product_category AS category,
    region,
    SUM(sales_amount) AS regional_sales,
    SUM(profit) AS regional_profit
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
  GROUP BY product, category, region
),
product_rank AS (
  SELECT
    *,
    SAFE_DIVIDE(regional_profit, regional_sales) AS margin,    
    RANK() OVER (PARTITION BY region ORDER BY regional_sales DESC) AS sales_rank,
    RANK() OVER (PARTITION BY region ORDER BY regional_profit DESC) AS profit_rank
  FROM product_region
)
SELECT
  region,
  product,
  category,
  sales_rank,
  FORMAT("%'.2f", regional_sales) AS regional_sales,
  profit_rank,
  FORMAT("%'.2f", regional_profit) AS regional_profit,
  FORMAT("%.2f%%", 100 * margin) AS profit_margin  
FROM product_rank
WHERE sales_rank <= 3
ORDER BY region, sales_rank;