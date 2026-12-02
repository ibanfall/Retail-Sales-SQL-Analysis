# null and blank data check
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(order_id IS NULL OR TRIM(order_id) = '') AS order_id,
  COUNTIF(order_date IS NULL OR TRIM(order_date) = '') AS order_date,
  COUNTIF(customer_id IS NULL OR TRIM(customer_id) = '') AS customer_id,
  COUNTIF(customer_name IS NULL OR TRIM(customer_name) = '') AS customer_name,
  COUNTIF(age IS NULL) AS age,
  COUNTIF(gender IS NULL OR TRIM(gender) = '') AS gender,
  COUNTIF(region IS NULL OR TRIM(region) = '') AS region,
  COUNTIF(city IS NULL OR TRIM(city) = '') AS city,
  COUNTIF(product_category IS NULL OR TRIM(product_category) = '') AS product_category,
  COUNTIF(product_name IS NULL OR TRIM(product_name) = '') AS product_name,
  COUNTIF(quantity IS NULL) AS quantity,
  COUNTIF(unit_price IS NULL) AS unit_price,
  COUNTIF(discount_pct IS NULL) AS discount_pct,
  COUNTIF(sales_amount IS NULL) AS sales_amount,
  COUNTIF(profit IS NULL) AS profit,
  COUNTIF(shipping_cost IS NULL) AS shipping_cost,
  COUNTIF(payment_method IS NULL OR TRIM(payment_method) = '') AS payment_method,
  COUNTIF(customer_satisfaction IS NULL) AS customer_satisfaction,
  COUNTIF(return_flag IS NULL) AS return_flag,
  COUNTIF(order_status IS NULL OR TRIM(order_status) = '') AS order_status,
  COUNTIF(days_to_ship IS NULL) AS days_to_ship
FROM `retail.sales`;

# duplicate orders check
SELECT *
FROM `retail.sales`
WHERE order_id IN (
    SELECT order_id
    FROM `retail.sales`
    GROUP BY order_id
    HAVING COUNT(order_id) > 1
 )