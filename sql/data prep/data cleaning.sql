CREATE TABLE `retail.sales_clean`
AS
WITH
  remove_null AS (
    SELECT *
    FROM `retail.sales`
    WHERE order_id IS NOT NULL
  ),
  deduplication AS (
    SELECT DISTINCT *
    FROM remove_null
  ),
  float_int_conversion AS (
    SELECT
      *
        REPLACE (
          CAST(age AS INT64) AS age,
          CAST(quantity AS INT64) AS quantity,
          CAST(customer_satisfaction AS INT64) AS customer_satisfaction,
          CAST(days_to_ship AS INT64) AS days_to_ship)
    FROM deduplication
  ),
  date_type_conversion AS (
    SELECT
      *
        REPLACE (
          COALESCE(
            SAFE.PARSE_DATE('%Y-%m-%d', TRIM(order_date)),
            SAFE.PARSE_DATE('%d/%m/%Y', TRIM(order_date)),
            SAFE.PARSE_DATE('%B %d, %Y', TRIM(order_date))) AS order_date)
    FROM float_int_conversion
  ),
  standardization AS (
    SELECT
      *
        REPLACE (
          CASE LOWER(TRIM(gender))
            WHEN 'm' THEN 'Male'
            WHEN 'male' THEN 'Male'
            WHEN 'f' THEN 'Female'
            WHEN 'female' THEN 'Female'
            WHEN 'other' THEN 'Other'
            ELSE gender
            END AS gender,
          INITCAP(TRIM(order_status)) AS order_status)
    FROM date_type_conversion
  ),
  status_flags AS (
    SELECT
      *,
      CASE
        WHEN age IS NULL THEN 'Missing'
        WHEN age <= 0 OR age > 100 THEN 'Invalid'
        WHEN age < 18 THEN 'Underage'
        ELSE 'Valid'
        END AS age_status,
      CASE
        WHEN quantity IS NULL THEN 'Missing'
        WHEN quantity <= 0 OR quantity > 100 THEN 'Invalid'
        ELSE 'Valid'
        END AS quantity_status,
      CASE
        WHEN days_to_ship IS NULL THEN 'Missing'
        WHEN days_to_ship < 0 OR days_to_ship > 21 THEN 'Invalid'
        ELSE 'Valid'
        END AS days_to_ship_status,
      CASE
        WHEN shipping_cost IS NULL THEN 'Missing'
        WHEN shipping_cost < 0 THEN 'Invalid'
        ELSE 'Valid'
        END AS shipping_cost_status
    FROM standardization
  )
SELECT * FROM status_flags;
