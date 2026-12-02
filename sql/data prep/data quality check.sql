-- categorical data check: gender, region, city, product_category, product_name, order_status, payment_method, return_flag
SELECT return_flag, COUNT(*) AS frequency
FROM `retail.sales`
WHERE order_id IS NOT NULL
GROUP BY return_flag;


-- numerical data check: age, quantity, unit_price, discount_pct, sales_amount, profit, shipping_cost, customer_satisfaction, days_to_ship
SELECT days_to_ship, COUNT(*) AS frequency, 
FROM `retail.sales`
WHERE order_id IS NOT NULL
GROUP BY days_to_ship
ORDER BY days_to_ship;

-- order date format check
SELECT
  CASE
    WHEN REGEXP_CONTAINS(TRIM(order_date), r'^\d{4}-\d{2}-\d{2}$') THEN 'YYYY-MM-DD'
    WHEN REGEXP_CONTAINS(TRIM(order_date), r'^\d{2}/\d{2}/\d{4}$') THEN 'DD/MM/YYYY'
    ELSE 'Other'
  END AS date_format,
  COUNT(*) AS row_count,
  MIN(order_date) AS example_min,
  MAX(order_date) AS example_max
FROM `retail.sales`
WHERE order_id IS NOT NULL
GROUP BY date_format
ORDER BY row_count DESC;