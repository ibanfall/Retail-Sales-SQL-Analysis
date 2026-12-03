-- categories return rate analysis
SELECT 
  product_category AS category,  
  COUNT(*) AS total_orders,
  COUNTIF(order_status = 'Returned') AS return_count,
  FORMAT('%.2F%%', 100 * (SAFE_DIVIDE (COUNTIF(order_status = 'Returned'), COUNT(*)))) AS return_rate,
  ROUND(AVG(customer_satisfaction), 2) AS avg_satisfaction
FROM `retail.sales_clean`
GROUP BY category
ORDER BY return_rate DESC;

-- order status satisfaction comparison
SELECT
  order_status,
  COUNT(*) AS total_orders,
  COUNT(customer_satisfaction) AS rated_orders,
  ROUND(AVG(customer_satisfaction), 2) AS avg_satisfaction
FROM `retail.sales_clean`
GROUP BY order_status
ORDER BY avg_satisfaction;

-- shipping days distribution check
SELECT days_to_ship, COUNT(*) AS row_count
FROM `retail.sales_clean`
WHERE days_to_ship_status = 'Valid'
GROUP BY days_to_ship
ORDER BY days_to_ship;

-- shipping days satisfaction analysis
WITH shipping_bands AS (
  SELECT
    customer_satisfaction,
    CASE
      WHEN days_to_ship <= 2 THEN 'Fast (0-2 days)'
      WHEN days_to_ship <= 5 THEN 'Standard (3-5 days)'
      WHEN days_to_ship <= 8 THEN 'Slow (6-8 days)'
      ELSE 'Very slow (9-10 days)'
    END AS shipping_band
  FROM `retail.sales_clean`
  WHERE days_to_ship_status = 'Valid'
)
SELECT
  shipping_band,
  COUNT(*) AS total_orders,
  COUNT(customer_satisfaction) AS rated_orders,
  ROUND(AVG(customer_satisfaction), 2) AS avg_satisfaction
FROM shipping_bands
GROUP BY shipping_band
ORDER BY shipping_band;
