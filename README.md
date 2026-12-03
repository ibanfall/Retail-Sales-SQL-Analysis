# Retail Sales Analysis

## Background and Overview

An online retailer based in India recorded about 4,300 raw orders across five regions and seven product categories from 2020 to 2024. To better understand customer behavior and find opportunities to grow revenue, this project uses SQL in BigQuery to clean the raw data and evaluate sales and profit trends, product and regional performance, discount effects, customer segments, and return rates.

The analysis focuses on the following areas:

- **Sales Performance**: yearly and seasonal trends in sales and profit, and the best and worst periods.
- **Product and Regional Performance**: the categories, products, and regions that contribute the most to sales and profit, and whether top sellers also earn the best margins.
- **Discounts and Customers**: how discount levels affect profit margin and order value, which customer segments buy the most, and how many customers reorder.
- **Operations**: return rates by product category and whether shipping time relates to customer satisfaction.

The Kaggle dataset can be found [here](https://www.kaggle.com/datasets/satyakidas07/retail-sales-dataset)  

> [!NOTE]
> The dataset is synthetic and was created for practice, so the findings demonstrate the analysis approach rather than real retail performance.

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

Data cleaning was performed in BigQuery before analysis. See [Appendix A: Data Preparation](#appendix-a-data-preparation) for the issues found and how each was handled, and [Appendix B: Query Showcase](#appendix-b-query-showcase) for the SQL files.

<br/>

## Executive Summary

The business generated **₹231.16M in sales** and **₹42.76M in profit** (18.50% margin) from **4,066 orders** between 2020 and 2024.

- **Trend:** Sales peaked in 2024 (₹50.34M), while profit peaked in 2022 (₹9.40M). Sales declined 5.59% in 2023 before recovering 7.34% in 2024. Annual margins remained relatively stable, ranging from 17.94% to 18.96%.
- **Seasonality:** July and August are the strongest months for sales, while January is the weakest. August ranks first in profit, followed by July. November and January are among the weakest months for profit.
- **Categories:** Electronics contributes 59.49% of sales but only 38.74% of profit (12.05% margin). Furniture contributes 37.19% of profit at a 28.22% margin.
- **Regions:** South leads with 22.83% of sales and 22.69% of profit. Central has the highest regional margin (19.26%), while East has the lowest (17.74%).
- **Discounts:** Deeper discounts do not consistently produce larger orders. The Very High band has the lowest average order value (₹40,729) and average profit (₹7,535), while margins across discounted groups remain relatively stable (18.38% to 18.74%).
- **Customers:** Ages 25-44 drive about two-thirds of valid-age sales. Only 2.12% of customers are repeat buyers.
- **Operations:** About 14.57% of orders are returned, with little variation by category. Shipping time shows no link to satisfaction.

<br/>

## Summary of Insights

### Sales Performance

| Year | Orders | Sales (₹M) | Profit (₹M) | Margin | Sales YoY |
| ---- | ------ | ---------- | ----------- | ------ | --------- |
| 2020 | 780    | 38.12      | 6.95        | 18.24% | N/A       |
| 2021 | 814    | 46.14      | 8.28        | 17.94% | +21.05%   |
| 2022 | 859    | 49.67      | 9.40        | 18.92% | +7.64%    |
| 2023 | 829    | 46.89      | 8.89        | 18.96% | -5.59%    |
| 2024 | 784    | 50.34      | 9.25        | 18.37% | +7.34%    |

- **No steady growth:** Sales increased from 2020 to 2022, declined in 2023, and recovered in 2024. Orders stayed between 780 and 859 a year. Sales peaked in 2024, while profit peaked in 2022.
- **Seasonality (all years combined):** July is the top month (₹26.22M, 11.34% of sales), followed by August (10.93%) and June (10.65%). January is the weakest (₹12.93M, 5.59%).
- **Sales vs. profit:** August ranks 1st in profit (₹4.84M) and 2nd in sales (10.93%), while July ranks 1st in sales (11.34%) and 2nd in profit (₹4.62M). January ranks last in both sales (5.59%) and profit (₹2.37M). November ranks 11th in profit (₹2.46M).

<br/>

### Product and Regional Performance

<table> <tr> <td valign="top">

| Category    | Sales share | Profit share | Margin |
| ----------- | ----------- | ------------ | ------ |
| Electronics | 59.49%      | 38.74%       | 12.05% |
| Furniture   | 24.38%      | 37.19%       | 28.22% |
| Sports      | 10.22%      | 12.22%       | 22.11% |
| Clothing    | 2.88%       | 5.48%        | 35.26% |
| Beauty      | 1.67%       | 4.07%        | 45.08% |
| Books       | 0.99%       | 2.14%        | 40.02% |
| Groceries   | 0.37%       | 0.16%        | 8.01%  |

</td> <td valign="top">

| Region  | Sales (₹M) | Profit (₹M) | Margin |
| ------- | ---------- | ----------- | ------ |
| South   | 52.77      | 9.70        | 18.39% |
| West    | 47.62      | 8.79        | 18.47% |
| East    | 47.40      | 8.41        | 17.74% |
| North   | 45.18      | 8.51        | 18.83% |
| Central | 38.18      | 7.35        | 19.26% |

</td> </tr> </table>

- **Top sellers do not earn the best margins.** Electronics, Furniture, and Sports make up 94.09% of sales. The highest margins (Beauty, Books, Clothing) belong to categories contributing less than 3% of sales each.
- **Regions:** South ranks 1st in sales (₹52.77M) and profit (₹9.70M). Central ranks 5th in sales and profit but has the best margin (19.26%) out of every region.

| Region      | Top 1                                                           | Top 2                                                           | Top 3                                                           |
| ----------- | --------------------------------------------------------------- | --------------------------------------------------------------- | --------------------------------------------------------------- |
| **Central** | **Smartphone** (Electronics)<br>Sales: ₹5.50M<br>Profit: ₹0.74M | **Laptop** (Electronics)<br>Sales: ₹3.95M<br>Profit: ₹0.44M     | **Camera** (Electronics)<br>Sales: ₹3.21M<br>Profit: ₹0.36M     |
| **East**    | **Headphones** (Electronics)<br>Sales: ₹6.63M<br>Profit: ₹0.73M | **Smartwatch** (Electronics)<br>Sales: ₹6.37M<br>Profit: ₹0.71M | **Smartphone** (Electronics)<br>Sales: ₹5.12M<br>Profit: ₹0.64M |
| **North**   | **Laptop** (Electronics)<br>Sales: ₹5.73M<br>Profit: ₹0.71M     | **Camera** (Electronics)<br>Sales: ₹5.53M<br>Profit: ₹0.68M     | **Headphones** (Electronics)<br>Sales: ₹3.89M<br>Profit: ₹0.46M |
| **South**   | **Headphones** (Electronics)<br>Sales: ₹7.29M<br>Profit: ₹0.92M | **Smartwatch** (Electronics)<br>Sales: ₹6.85M<br>Profit: ₹0.90M | **Laptop** (Electronics)<br>Sales: ₹6.68M<br>Profit: ₹0.79M     |
| **West**    | **Laptop** (Electronics)<br>Sales: ₹5.97M<br>Profit: ₹0.65M     | **Tablet** (Electronics)<br>Sales: ₹5.85M<br>Profit: ₹0.72M     | **Headphones** (Electronics)<br>Sales: ₹4.95M<br>Profit: ₹0.57M |

- **Top seller per region:** Smartphone (Central), Headphones (East), Laptop (North), Headphones (South), and Laptop (West). The top 3 in each region:
  - **Central:** Smartphone (₹5.50M sales, ₹0.74M profit), Laptop (₹3.95M, ₹0.44M), Camera (₹3.21M, ₹0.36M)
  - **East:** Headphones (₹6.63M sales, ₹0.73M profit), Smartwatch (₹6.37M, ₹0.71M), Smartphone (₹5.12M, ₹0.64M)
  - **North:** Laptop (₹5.73M sales, ₹0.71M profit), Camera (₹5.53M, ₹0.68M), Headphones (₹3.89M, ₹0.46M)
  - **South:** Headphones (₹7.29M sales, ₹0.92M profit), Smartwatch (₹6.85M, ₹0.90M), Laptop (₹6.68M, ₹0.79M)
  - **West:** Laptop (₹5.97M sales, ₹0.65M profit), Tablet (₹5.85M, ₹0.72M), Headphones (₹4.95M, ₹0.57M)
- **Margins:** All 15 listed products are Electronics, with margins ranging from 10.94% to 13.48%, below the 18.50% overall margin.

<br/>

### Discounts

| Discount band      | Orders | Avg order value (₹) | Margin | Avg profit (₹) |
| ------------------ | ------ | ------------------- | ------ | -------------- |
| None               | 40     | 123,197             | 15.71% | 19,350         |
| Low (1-10%)        | 996    | 61,570              | 18.43% | 11,345         |
| Medium (11-20%)    | 907    | 63,024              | 18.74% | 11,811         |
| High (21-30%)      | 1,001  | 57,170              | 18.38% | 10,510         |
| Very High (31-40%) | 988    | 40,729              | 18.50% | 7,535          |
| Missing            | 134    | 76,726              | 19.57% | 15,014         |

- **Deeper discounts did not produce bigger orders:** Among discounted groups, average order value is highest in the Medium band (₹63,024), then falls to ₹40,729 in the Very High band. Average quantity does not consistently increase with discount depth, ranging from 5.30 to 5.64 units.
- **Margins remain relatively stable:** Margins across discounted groups range from 18.38% to 18.74%. However, the Very High band has the lowest average profit per order (₹7,535), compared with ₹11,811 in the Medium band.
- **Non-discounted and missing records:** The None band contains only 40 orders, so its high average order value should be interpreted cautiously. Another 134 orders have missing discount values. Both groups are retained for context but excluded from comparisons of discount effectiveness.

<br/>

### Customer Segments

| Gender | Sales (₹M) | Sales share | Profit (₹M) | Avg order value (₹) |
| ------ | ---------- | ----------- | ----------- | ------------------- |
| Other  | 82.56      | 35.71%      | 15.05       | 60,572              |
| Male   | 81.33      | 35.18%      | 14.58       | 59,367              |
| Female | 67.27      | 29.10%      | 13.14       | 50,466              |

- **Gender:** Other leads with ₹82.56M (35.71% of sales), narrowly ahead of Male at ₹81.33M (35.18%). Female contributes ₹67.27M (29.10%). Other and Male together account for 70.89% of sales. Female has the lowest average order value (₹50,466), compared with ₹60,572 for Other and ₹59,367 for Male.

| Age group | Orders | Order share | Sales (₹M) | Profit (₹M) |
| --------- | ------ | ----------- | ---------- | ----------- |
| 18–24     | 485    | 13.41%      | 30.54      | 5.61        |
| 25–34     | 1,203  | 33.27%      | 66.68      | 12.10       |
| 35–44     | 1,142  | 31.58%      | 67.25      | 12.74       |
| 45–54     | 605    | 16.73%      | 30.58      | 6.14        |
| 55+       | 181    | 5.01%       | 10.42      | 1.73        |

- **Age (valid ages and quantities only):** 35–44 generates the highest sales (₹67.25M) and profit (₹12.74M), while 25–34 has the most orders (1,203, or 33.27%). Together, these groups account for 64.85% of valid-age orders.
- **Repeat buyers:** 79 of 3,986 customers (1.98%) placed more than one order.

<br/>

### Returns and Satisfaction

| Order Status | Total Orders | Rated Orders | Avg. Satisfaction |
| ------------ | -----------: | -----------: | ----------------: |
| Returned     |          612 |          552 |              2.46 |
| Cancelled    |          346 |          325 |              2.92 |
| Pending      |          184 |          171 |              3.09 |
| Delivered    |        2,731 |        2,503 |              3.13 |
| Shipped      |          327 |          303 |              3.16 |

- **Returns and satisfaction:** Returned orders have the lowest average satisfaction (2.46), compared with 3.13 for delivered orders. This suggests an association between returns and lower customer satisfaction.
- **Return rate by category:** Return rates range from 13.52% (Books) to 15.79% (Electronics), with a 14.57% overall rate. Sports and Electronics have relatively high return rates and lower satisfaction ratings.
- **Shipping time and satisfaction:** Average satisfaction remains relatively consistent across shipping bands (2.99–3.09), showing no clear relationship between shipping duration and customer satisfaction.

<br/>

## Recommendations

| Priority   | Recommendation                                            | Supporting Insight                                                                                                            | Suggested Action                                                                                                                                                  | Related Team                  |
| ---------- | --------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------- |
| **High**   | **Improve Electronics profitability**                     | Electronics contributes 59.49% of sales but only 38.74% of profit, with a 12.05% margin.                                      | Review supplier costs, pricing strategies, and discount policies for high-selling products such as Headphones, Laptops, and Smartphones.                          | Finance / Sales               |
| **High**   | **Investigate sales and profit fluctuations**             | Sales declined 5.59% in 2023 before recovering 7.34% in 2024, while profit peaked in 2022.                                    | Examine changes in product mix, order value, and regional performance across years to identify factors behind the fluctuations.                                   | Finance / Sales               |
| **Medium** | **Reassess deep discount strategies**                     | The 31–40% discount band has the lowest average order value (₹40,729) and average profit (₹7,535) among discounted groups.    | Review the effectiveness of deeper discounts and test alternative discount levels, particularly the 11–20% range, against comparable customer and product groups. | Marketing / Finance           |
| **Medium** | **Investigate product returns and customer satisfaction** | Electronics has the highest category return rate (15.79%), while returned orders have the lowest average satisfaction (2.46). | Examine return reasons for high-return categories and review product descriptions, quality checks, and fulfillment processes.                                     | Operations / Customer Service |
| **Low**    | **Strengthen customer retention**                         | Only 79 of 3,986 customers (1.98%) placed more than one order.                                                                | Validate customer records and explore targeted retention campaigns or loyalty incentives to encourage repeat purchases.                                           | Marketing / CRM               |

<br/>

## Limitations and Caveats

- **Synthetic data:** The dataset is generated for practice, so observed patterns may not reflect actual retail behavior. Findings demonstrate analytical methods rather than real business performance.
- **Order status and revenue interpretation:** Cancelled, Pending, and Returned orders are included in the sales and profit analyses. Therefore, reported figures may not represent realized revenue or finalized profit.
- **Data exclusions:** Records with missing or invalid values are excluded from relevant analyses, particularly those involving quantities, discounts, customer ages, and shipping times. This may affect the representativeness of certain findings.

<br/>

## Appendix A: Data Preparation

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


<br/>

## Appendix B: Query Showcase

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
