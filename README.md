# Retail Sales Analysis

## Background and Overview

This project analyzes about 4,300 raw e-commerce orders from an Indian online retailer, covering five regions and seven product categories from 2020 to 2024. Using SQL in BigQuery, I cleaned an intentionally messy dataset and answered five business questions on sales trends, product and regional performance, discounting, customer segments, and returns.

Analysis areas:

- **Sales Performance**: yearly and seasonal trends in sales and profit.
- **Product and Regional Performance**: which categories, products, and regions drive sales and profit, and at what margin.
- **Discounts and Customers**: how discount levels relate to margin and order value, who buys, and how often they return.
- **Operations**: return rates by category and shipping time versus satisfaction.

The Kaggle dataset can be found [here](https://www.kaggle.com/datasets/satyakidas07/retail-sales-dataset)  
The SQL files are in the [`sql`](sql/) folder (see [Query Showcase](#query-showcase)).

<br/>

## Query Showcase

| File                                                                                                    | Purpose                                                        |
| ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| [`null and duplicates.sql`](<sql/data prep/null and duplicates.sql>)                                    | Counts null/blank values per column and finds duplicate orders |
| [`data quality check.sql`](<sql/data prep/data quality check.sql>)                                      | Checks categorical values, numeric ranges, and date formats    |
| [`data cleaning.sql`](<sql/data prep/data cleaning.sql>)                                                | Builds the `sales_clean` table                                 |
| [`trend analysis.sql`](<sql/analysis/trend analysis.sql>)                                               | Q1: yearly and monthly sales and profit                        |
| [`product analysis.sql`](<sql/analysis/product analysis.sql>)                                           | Q2: category, region, and top products                         |
| [`discount analysis.sql`](<sql/analysis/discount analysis.sql>)                                         | Q3: margin and order value by discount band                    |
| [`customer analysis.sql`](<sql/analysis/customer analysis.sql>)                                         | Q4: gender, age group, and repeat buyers                       |
| [`return rate and satisfaction analysis.sql`](<sql/analysis/return rate and satisfaction analysis.sql>) | Q5: return rate and shipping time vs. satisfaction             |

<br/>

## Data Structure Overview

Each record is one order. The raw table (`retail.sales`) has 21 columns; the cleaned table (`retail.sales_clean`) has **4,200 orders** and adds four status flag columns.

| Field                                                                          | Description                                                       |
| ------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| `order_id`, `order_date`                                                       | Order identifier and date                                         |
| `customer_id`, `customer_name`, `age`, `gender`                                | Customer details                                                  |
| `region`, `city`                                                               | Location (North, South, East, West, Central)                      |
| `product_category`, `product_name`                                             | Category (7) and specific product                                 |
| `quantity`, `unit_price`, `discount_pct`                                       | Units, price per unit (₹), discount (0-1)                         |
| `sales_amount`, `profit`, `shipping_cost`                                      | Order value, profit, and shipping cost (₹)                        |
| `payment_method`                                                               | Debit Card, Credit Card, UPI, EMI, Net Banking, Cash on Delivery  |
| `customer_satisfaction`                                                        | Rating from 1 to 5                                                |
| `return_flag`, `order_status`                                                  | Returned or not; Delivered, Shipped, Pending, Cancelled, Returned |
| `days_to_ship`                                                                 | Days taken to ship                                                |
| `age_status`, `quantity_status`, `days_to_ship_status`, `shipping_cost_status` | Added flags: Valid, Missing, Invalid (and Underage for age)       |

<br/>

## Data Preparation

The raw data was cleaned in BigQuery and saved as `sales_clean`. Counts below are from the raw table, before deduplication.

| Issue                                                     | Rows affected   | Treatment                                    |
| --------------------------------------------------------- | --------------- | -------------------------------------------- |
| Fully empty rows                                          | 30              | Removed                                      |
| Exact duplicate orders                                    | 80              | Removed                                      |
| Three date formats (YYYY-MM-DD, DD/MM/YYYY, MMM DD, YYYY) | all             | Parsed to `DATE`                             |
| Inconsistent `gender`                                     | n/a             | Standardized to Male, Female, Other          |
| Inconsistent `order_status` casing                        | n/a             | Standardized with `INITCAP`                  |
| Missing `age` / `quantity` / `days_to_ship`               | 130 / 110 / 100 | Kept as NULL, flagged `Missing`              |
| Missing `discount_pct` / `customer_satisfaction`          | 137 / 348       | Kept as NULL, excluded from related analyses |
| Invalid `age` (≤ 0 or > 100)                              | 26              | Kept, flagged `Invalid`                      |
| Underage `age` (1-17)                                     | 320             | Kept, flagged `Underage`                     |
| Invalid `quantity` (≤ 0 or > 100)                         | 26              | Kept, flagged `Invalid`                      |
| Negative `shipping_cost`                                  | 2               | Kept, flagged `Invalid`                      |
| Invalid `days_to_ship` (< 0 or > 21)                      | 11              | Kept, flagged `Invalid`                      |

Age-group and shipping analyses use only rows flagged `Valid`. Sales and profit totals include all order statuses.

<br/>

## Executive Summary

The business generated **₹264.27M in sales** and **₹49.52M in profit** (18.74% margin) from **4,200 orders** between 2020 and 2024.

- **Trend:** Sales peaked in 2023 (₹64.53M) and fell 21.45% in 2024. Margin slipped from about 19.5% in 2020-21 to 17.66% in 2023. Order counts stayed flat, so the swings come from order value.
- **Seasonality:** January and April to August are the strongest months. October to December and February are the weakest.
- **Categories:** Electronics is 58.90% of sales but only 38.59% of profit (12.28% margin). Furniture delivers 32.32% of profit at a 28.22% margin.
- **Regions:** South leads with 27.82% of sales. Margins differ by under 2.5 points across regions.
- **Discounts:** Deeper discounts did not lift order value or quantity, and the 31-40% band has the lowest profit per order.
- **Customers:** Ages 25-44 drive about two-thirds of valid-age sales. Only 2.12% of customers are repeat buyers.
- **Operations:** About 14.6% of orders are returned, with little variation by category. Shipping time shows no link to satisfaction.

<br/>

## Summary of Insights

### Sales Performance

| Year | Orders | Sales (₹M) | Profit (₹M) | Margin | Sales YoY |
| ---- | ------ | ---------- | ----------- | ------ | --------- |
| 2020 | 804    | 41.06      | 7.99        | 19.45% | N/A       |
| 2021 | 836    | 57.65      | 11.25       | 19.51% | +40.41%   |
| 2022 | 883    | 50.35      | 9.57        | 19.01% | -12.66%   |
| 2023 | 856    | 64.53      | 11.40       | 17.66% | +28.17%   |
| 2024 | 821    | 50.69      | 9.32        | 18.38% | -21.45%   |

- **No steady growth:** sales alternate between rises and falls. Orders stay between 804 and 883 a year, so order value drives the changes.
- **2023 had the most revenue but the thinnest margin:** profit grew 19.09% against 28.17% for sales.
- **Seasonality (all years combined):** January is the top month (₹32.96M, 12.47% of sales), followed by April (10.74%) and August (10.48%). December is the weakest (₹13.79M, 5.22%).
- **August is the profit leader** (₹5.76M, 20.80% margin) despite ranking 3rd in sales. November has the lowest margin (16.98%).

### Product and Regional Performance

| Category    | Sales share | Profit share | Margin |
| ----------- | ----------- | ------------ | ------ |
| Electronics | 58.90%      | 38.59%       | 12.28% |
| Furniture   | 21.46%      | 32.32%       | 28.22% |
| Sports      | 11.99%      | 14.12%       | 22.06% |
| Clothing    | 4.38%       | 8.44%        | 36.16% |
| Beauty      | 1.47%       | 3.53%        | 45.06% |
| Books       | 1.43%       | 2.84%        | 37.21% |
| Groceries   | 0.38%       | 0.16%        | 7.85%  |

- **Top sellers do not earn the best margins.** Electronics, Furniture, and Sports make up 92.35% of sales. The highest margins (Beauty, Books, Clothing) sit in categories under 5% of sales each.
- **Regions:** South ranks 1st in sales (₹73.52M) and profit (₹13.26M). Central ranks 5th in sales but has the best margin (20.37%). Region matters far less for margin than category does.
- **Top products:** 14 of the 15 top-3 regional products are Electronics, at margins of 10.96% to 13.72%, below the 18.74% overall margin. The exception is North's Tennis Racket (21.96%).
- **South's Tablet** sells ₹20.83M, about 2.9x the next South product.

### Discounts

| Discount band      | Orders | Avg order value (₹) | Margin | Avg profit (₹) |
| ------------------ | ------ | ------------------- | ------ | -------------- |
| Low (1-10%)        | 1,031  | 63,274              | 19.26% | 12,187         |
| Medium (11-20%)    | 945    | 61,669              | 18.91% | 11,664         |
| High (21-30%)      | 1,022  | 63,931              | 18.82% | 12,031         |
| Very High (31-40%) | 1,023  | 41,834              | 19.60% | 8,198          |

- **Deeper discounts did not produce bigger orders:** average order value is flat from Low to High, and units per order fall from 8.24 to 6.49 across the four bands.
- **Margin barely changes** (18.82% to 19.60%), but the Very High band earns about a third less profit per order.
- The "None" band (44 orders) and the 135 orders with no discount value are excluded from the comparison. See Limitations.

### Customer Segments

- **Gender:** Male leads at ₹92.99M (35.19% of sales), then Female (32.47%) and Other (32.34%). The gaps are small, and Male's lead comes from larger orders (₹66,041 vs. ₹62,502 for Female).
- **Age (valid ages only):** 35-44 is the top group at ₹75.76M with the highest average order value (₹64,478). 25-34 has the most orders (1,256) but lower order value (₹55,685). Together they are 65.03% of valid-age orders.
- **Smallest groups:** 55+ has 183 orders (4.90%) and 18-24 has 500 (13.38%).
- **Repeat buyers:** only 87 of 4,112 customers (2.12%) ordered more than once.

### Returns and Satisfaction

- **Return rate by category** ranges from 13.52% (Books) to 15.79% (Electronics), with 14.57% overall. The 2.27-point spread is small.
- **Shipping time and satisfaction:** average ratings are 3.09 (0-2 days), 2.99 (3-5), 3.00 (6-8), and 3.01 (9-10). There is no clear relationship.

<br/>

## Recommendations

| Priority   | Recommendation                                          | Supporting Insight                                                                     | Suggested Action                                                                              | Related Team           |
| ---------- | ------------------------------------------------------- | -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- | ---------------------- |
| **High**   | **Improve Electronics margin**                          | Electronics is 58.90% of sales but earns a 12.28% margin.                              | Review supplier cost, pricing, and discounting on top products such as Tablet and Smartphone. | Finance / Pricing      |
| **High**   | **Investigate the 2023 margin dip and 2024 sales drop** | Margin fell to 17.66% in 2023, and sales fell 21.45% in 2024 on flat order counts.     | Break down order value and product mix by year to find the cause.                             | Finance                |
| **Medium** | **Grow Furniture**                                      | It earns 32.32% of profit at a 28.22% margin.                                          | Expand range and promotion, and track share of sales.                                         | Merchandising          |
| **Medium** | **Re-test deep discounts**                              | The 31-40% band shows lower order value, fewer units, and the lowest profit per order. | Cap discounts and A/B test against the 11-30% range.                                          | Marketing              |
| **Medium** | **Plan around seasonality**                             | January and April to August are strong, October to December weak.                      | Align stock and campaigns, including off-season offers.                                       | Operations / Marketing |
| **Low**    | **Build repeat-purchase incentives**                    | Only 2.12% of customers reorder.                                                       | Pilot a loyalty program after confirming `customer_id` reliability.                           | Marketing              |

**Next steps for analysis**

- Break down the 2023 and 2024 changes by category and region.
- Measure returned revenue by category, not just return counts.
- Check whether `customer_id` reliably identifies repeat customers.

<br/>

## Limitations and Caveats

- **Synthetic data:** the dataset is generated for practice, so patterns (flat relationships, an even split of "Other" gender, discounts evenly spread) illustrate method rather than real retail behavior.
- **All order statuses included:** Cancelled, Pending, and Returned orders are counted in sales and profit, which overstates realized revenue.
- **Invalid quantities retained:** 26 orders with invalid quantities (0.62% of orders) stay in the totals. The "None" discount band has only 44 orders and an average order value of ₹507,782, about 8x the other bands, which suggests extreme values, so it is not used for comparison.
- **Margin definition:** margin is total profit divided by total sales, not an average of per-order margins.
- **Excluded rows:** about 11% of orders lack a valid age, so age results cover 3,738 of 4,200 orders. Discount and satisfaction results exclude rows with missing values.
- **Association only:** the data cannot show whether discounts, shipping speed, or other factors cause the differences observed.
- **Customer IDs:** the 2.12% repeat rate is low enough that IDs may not track real customers.
