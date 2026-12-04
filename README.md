# Retail Sales Analysis – Brazilian E-commerce

## Project Overview
This project analyses Brazilian e-commerce sales, customer behaviour, product categories, regional performance, and delivery efficiency using PostgreSQL and Power BI. The goal is to turn raw transactional data into practical business insights that can support sales, marketing, inventory, and logistics decisions.

## Business Questions
- How are delivered sales performing over time?
- Which product categories and customer states contribute the most sales?
- Are customers returning to make additional purchases?
- How often are delivered orders late?
- How significant are freight costs compared with product sales?
- Which states have the highest freight cost burden?

## Dataset
The project uses the Brazilian E-Commerce Public Dataset by Olist. The analysis uses these six tables:
- `orders` – order status and purchase/delivery dates
- `order_items` – product prices and freight values
- `customers` – customer identifiers and state
- `products` – product details and category
- `sellers` – seller information
- `product_category_name_translation` – Portuguese-to-English category names

## Tools
- PostgreSQL – data querying and business analysis
- Power BI – interactive dashboard and KPI visualisation
- SQL – data aggregation, validation, and insight generation

## Analysis Approach
1. Loaded the dataset tables into PostgreSQL.
2. Joined related tables using customer, order, product, and seller identifiers.
3. focused the main dashboard sales KPIs on orders with `order_status = 'delivered'`.
4. Calculated sales, order count, average order value, category and state contributions, repeat-customer rate, late-delivery rate, and freight burden.
5. Validated key findings with SQL and presented them in Power BI.

## Key Dashboard KPIs

| KPI | Result |
|---|---:|
| Delivered product sales | R$13,221,498.11 |
| Delivered orders | 96,478 |
| Average order value (sales / delivered orders) | R$137.04 |
| Late delivery rate (orders with both delivery dates available) | 8.11% |
| Freight cost as a percentage of delivered product sales | 16.63% |
| Repeat customer rate (delivered customers) | 3.00% |

**Metric definition:** Delivered product sales use `order_items.price` for delivered orders. Freight is analysed separately using `order_items.freight_value`. Average order value is delivered product sales divided by delivered order count; it excludes freight.

## Key Business Insights

### 1. Strong year-over-year sales growth
Delivered product sales from January–August 2017 were approximately **R$2.99 million**, compared with approximately **R$7.22 million** from January–August 2018. This is around **2.41 times the sales**, or approximately **141% growth**.
- **Business meaning:** The comparable eight-month period shows a substantial increase in delivered sales.
- **Action:** Review the products, campaigns, customer segments, and regions contributing to this growth and identify practices worth repeating.

### 2. Sales are concentrated in a small number of states
The three leading states—São Paulo (SP), Rio de Janeiro (RJ), and Minas Gerais (MG)—account for approximately **63.38%** of delivered product sales.
- **Business meaning:** A large share of revenue depends on a small group of geographic markets.
- **Action:** Maintain strong service and inventory availability in these markets while investigating growth opportunities in lower-contribution states.

### 3. A small group of categories contributes a substantial share
The five leading product categories contribute approximately **40.37%** of delivered product sales.
- **Business meaning:** A focused set of categories represents a significant part of sales.
- **Action:** Monitor stock availability and category-level demand, and plan targeted promotions without neglecting smaller categories.

### 4. Repeat purchasing is low
The repeat customer rate is approximately **3.00%**, calculated using customers with at least one delivered order and identifying customers with more than one delivered order.
- **Business meaning:** Most customers in this dataset did not make another delivered purchase during the observed period.
- **Action:** Test post-purchase communication, loyalty incentives, personalised recommendations, and customer feedback programmes.

### 5. Some delivered orders arrive later than estimated
Approximately **8.11%** of delivered orders with both an actual delivery date and an estimated delivery date were delivered after the estimate.
- **Business meaning:** Delivery delays affect a measurable share of orders with complete date information.
- **Action:** Monitor late-delivery trends by region and seller, review logistics partner performance, and investigate recurring delay causes.

### 6. Freight is a meaningful cost relative to product sales
Freight value is approximately **16.63%** of delivered product sales overall. The freight burden varies by customer state, with some states showing a higher freight-to-product-sales ratio.
- **Business meaning:** Shipping costs can materially affect order economics, and the burden is not uniform across states.
- **Action:** Review shipping rates, delivery routes, packaging, and carrier options in states with higher freight burden.

## Business Recommendations
1. **Improve customer retention:** Introduce post-purchase engagement and test loyalty or repeat-purchase campaigns.
2. **Plan category inventory:** Use category sales contribution to guide stock planning and promotions.
3. **Balance geographic growth:** Protect service levels in top states and explore demand in other regions.
4. **Improve delivery reliability:** Track late deliveries and investigate patterns by state, seller, and logistics partner.
5. **Optimise freight spending:** Review high freight-burden states and evaluate carrier and shipping options.

## Dashboard
The Power BI dashboard includes:
- Delivered sales, delivered orders, and average order value KPI cards
- Monthly delivered sales trend
- Top product categories by delivered sales
- Top customer states by delivered sales
- Late delivery rate
- Freight cost as a percentage of delivered sales
- Repeat customer rate
- States with the highest freight cost burden

Add the dashboard screenshot to the repository root using the filename `retail_dashboard.png`. The image below will then display automatically on GitHub.

![Retail Sales Analysis Dashboard](retail_dashboard.png)

## Data Notes and Limitations
- The main sales KPIs use delivered orders only, so the dashboard is consistent across sales-related visuals.
- Product sales use `order_items.price`; freight is shown separately and is not included in the sales KPI or average order value.
- The late-delivery rate denominator includes delivered orders with both actual and estimated delivery dates. Eight delivered records were excluded because one or both dates were missing.
- Repeat-customer rate is based on `customer_unique_id`, not `customer_id`, and counts delivered orders only.
- The year-over-year comparison uses January–August for both 2017 and 2018 to compare the same months.
- This is historical dataset analysis; findings describe the available dataset period and should not be interpreted as current market performance.

## Repository Files
- `README.md` – project overview, business insights, recommendations, and dashboard.
- `SQL_Queries.md` – PostgreSQL queries used for KPI calculations and insight validation.
- `retail_dashboard.png` – Power BI dashboard screenshot.
- `Retail_Sales_Analysis_Final.pbix` – Power BI report file (add this if you want to share the editable report).

## Conclusion
The analysis indicates strong growth in delivered sales, concentration of revenue in a few states and categories, low repeat purchasing, measurable delivery delays, and meaningful freight costs. These findings can help guide customer retention, inventory planning, geographic strategy, and logistics optimisation.
