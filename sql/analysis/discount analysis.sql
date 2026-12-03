-- checking the discount range distribution
SELECT discount_pct, COUNT(*) AS row_count
FROM `retail.sales_clean`
GROUP BY discount_pct
ORDER BY discount_pct;

-- discount analysis
WITH sales_discount_bands AS (
  SELECT
    profit,
    sales_amount,
    quantity,
    discount_pct,
    CASE
      WHEN discount_pct = 0 THEN 'None'
      WHEN discount_pct > 0 AND discount_pct <= 0.10 THEN 'Low (1-10%)'
      WHEN discount_pct > 0.10 AND discount_pct <= 0.20 THEN 'Medium (11-20%)'
      WHEN discount_pct > 0.20 AND discount_pct <= 0.30 THEN 'High (20-30%)'
      WHEN discount_pct > 0.30 THEN 'Very High (30-40%)'
      ELSE 'Unknown'
    END AS discount_band
  FROM `retail.sales_clean`
  WHERE quantity_status = 'Valid'
)
SELECT
  discount_band,
  COUNT(*) AS order_count,
  FORMAT("%.2f%%", 100 * SAFE_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER ())) AS pct_of_orders,
  FORMAT("%'.2f", AVG(sales_amount)) AS average_order_value,
  FORMAT('%.2F%%', SUM(profit) / NULLIF(SUM(sales_amount), 0) * 100) AS profit_margin_pct,
  FORMAT("%'.2f", AVG(profit)) AS average_profit,
  FORMAT("%'.2f", AVG(quantity)) AS average_quantity
FROM sales_discount_bands
GROUP BY discount_band
ORDER BY
  CASE discount_band
    WHEN 'None' THEN 1
    WHEN 'Low (1-10%)' THEN 2
    WHEN 'Medium (11-20%)' THEN 3
    WHEN 'High (20-30%)' THEN 4
    WHEN 'Very High (30-40%)' THEN 5
    ELSE 6
  END