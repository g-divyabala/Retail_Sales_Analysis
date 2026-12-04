# Retail Sales Analysis – PostgreSQL Queries

These queries support the KPIs and business insights in the Retail Sales Analysis project. They use the Olist-style PostgreSQL tables in the `public` schema.

> **Important metric definitions**
> - Main sales analysis uses `orders.order_status = 'delivered'`.
> - Product sales use `order_items.price`; freight is calculated separately from `order_items.freight_value`.
> - Average order value (AOV) = delivered product sales / delivered orders.
> - Repeat customers are identified with `customers.customer_unique_id`, not `customer_id`.

## 1. Delivered Sales, Orders, and Average Order Value

```sql
SELECT
    SUM(oi.price) AS total_sales_delivered,
    COUNT(DISTINCT o.order_id) AS total_orders_delivered,
    ROUND(
        SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';
```

**Validated result:** Sales = R$13,221,498.11; delivered orders = 96,478; AOV = R$137.04.

## 2. Monthly Delivered Sales Trend

```sql
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS sales_month,
    ROUND(SUM(oi.price), 2) AS delivered_sales
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= DATE '2017-01-01'
  AND o.order_purchase_timestamp < DATE '2018-09-01'
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY sales_month;
```

**Business use:** Shows the monthly trend for January 2017 through August 2018, avoiding partial months outside the selected comparison window.

## 3. Compare January–August Sales: 2017 vs 2018

```sql
WITH yearly_sales AS (
    SELECT
        EXTRACT(YEAR FROM o.order_purchase_timestamp)::int AS sales_year,
        SUM(oi.price) AS delivered_sales
    FROM public.orders o
    JOIN public.order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND (
          (o.order_purchase_timestamp >= DATE '2017-01-01'
           AND o.order_purchase_timestamp < DATE '2017-09-01')
          OR
          (o.order_purchase_timestamp >= DATE '2018-01-01'
           AND o.order_purchase_timestamp < DATE '2018-09-01')
      )
    GROUP BY EXTRACT(YEAR FROM o.order_purchase_timestamp)
)
SELECT
    sales_year,
    ROUND(delivered_sales, 2) AS delivered_sales
FROM yearly_sales
ORDER BY sales_year;
```

To calculate the percentage growth from those results:

```sql
WITH yearly_sales AS (
    SELECT
        EXTRACT(YEAR FROM o.order_purchase_timestamp)::int AS sales_year,
        SUM(oi.price) AS delivered_sales
    FROM public.orders o
    JOIN public.order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND (
          (o.order_purchase_timestamp >= DATE '2017-01-01'
           AND o.order_purchase_timestamp < DATE '2017-09-01')
          OR
          (o.order_purchase_timestamp >= DATE '2018-01-01'
           AND o.order_purchase_timestamp < DATE '2018-09-01')
      )
    GROUP BY EXTRACT(YEAR FROM o.order_purchase_timestamp)
)
SELECT
    ROUND(
        100.0 * (
            MAX(delivered_sales) FILTER (WHERE sales_year = 2018)
            / NULLIF(MAX(delivered_sales) FILTER (WHERE sales_year = 2017), 0)
            - 1
        ),
        2
    ) AS growth_percentage
FROM yearly_sales;
```

**Validated result:** 2017 Jan–Aug = R$2,993,456.13; 2018 Jan–Aug = R$7,218,125.12; growth is approximately 141% (2018 is about 2.41 times 2017).

## 4. Delivered Sales by Product Category

```sql
SELECT
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS product_category,
    ROUND(SUM(oi.price), 2) AS delivered_sales
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
JOIN public.products p
    ON oi.product_id = p.product_id
LEFT JOIN public.product_category_name_translation pct
    ON p.product_category_name = pct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY delivered_sales DESC;
```

**Validated top five categories:**
- health_beauty – R$1,233,131.72
- watches_gifts – R$1,166,176.98
- bed_bath_table – R$1,023,434.76
- sports_leisure – R$954,852.55
- computers_accessories – R$888,724.61

Together, the top five categories contribute approximately 40.37% of delivered product sales.

## 5. Delivered Sales by Customer State

```sql
SELECT
    c.customer_state,
    ROUND(SUM(oi.price), 2) AS delivered_sales
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
JOIN public.customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY delivered_sales DESC;
```

**Validated leading states:** SP = R$5,067,633.16; RJ = R$1,759,651.13; MG = R$1,552,481.83. Together, these states contribute approximately 63.38% of delivered sales.

## 6. Repeat Customer Rate (Delivered Orders)

```sql
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS delivered_order_count
    FROM public.customers c
    JOIN public.orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) FILTER (WHERE delivered_order_count > 1) AS repeat_customers,
    COUNT(*) AS customers_with_delivered_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE delivered_order_count > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_percentage
FROM customer_order_counts;
```

**Validated result:** Approximately 2,801 repeat customers out of 93,358 customers with delivered orders = 3.00%.

## 7. Late Delivery Rate

```sql
SELECT
    COUNT(DISTINCT order_id) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_delivered_orders,
    COUNT(DISTINCT order_id) AS delivered_orders_with_both_dates,
    ROUND(
        100.0 * COUNT(DISTINCT order_id) FILTER (
            WHERE order_delivered_customer_date > order_estimated_delivery_date
        )
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS late_delivery_rate_percentage
FROM public.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;
```

**Validated result:** 7,826 late orders out of 96,470 delivered orders with both dates = 8.11%. Eight delivered records are excluded because at least one of the two dates is missing.

## 8. Freight Cost as a Percentage of Delivered Product Sales

```sql
SELECT
    ROUND(SUM(oi.freight_value), 2) AS total_delivered_freight,
    ROUND(SUM(oi.price), 2) AS total_delivered_product_sales,
    ROUND(
        100.0 * SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0),
        2
    ) AS freight_cost_percentage
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';
```

**Validated result:** Freight = R$2,198,275.64; delivered product sales = R$13,221,498.11; freight burden = 16.63%.

## 9. Freight Cost Burden by Customer State

```sql
SELECT
    c.customer_state,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price), 2) AS delivered_product_sales,
    ROUND(
        100.0 * SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0),
        2
    ) AS freight_cost_percentage
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
JOIN public.customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY freight_cost_percentage DESC;
```

**Business use:** Identifies states where freight is high relative to product sales. Compare both the percentage and the underlying sales/freight amounts before making operational decisions.

## 10. November 2017 Sales – Understand Different Metric Definitions

```sql
SELECT
    ROUND(SUM(oi.price) FILTER (
        WHERE o.order_status = 'delivered'
    ), 2) AS delivered_product_sales,
    ROUND(SUM(oi.price), 2) AS all_status_product_sales,
    ROUND(SUM(oi.price + oi.freight_value) FILTER (
        WHERE o.order_status = 'delivered'
    ), 2) AS delivered_sales_including_freight,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS all_status_sales_including_freight
FROM public.orders o
JOIN public.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_purchase_timestamp >= TIMESTAMP '2017-11-01'
  AND o.order_purchase_timestamp < TIMESTAMP '2017-12-01';
```

**Metric note:** The mentor's approximate R$1.01 million November 2017 figure matches all-status product sales, not delivered-only product sales. Keep this distinction clear when comparing it with the delivered-only dashboard.

## 11. Average Basket Value for Delivered Orders Containing Watches & Gifts

```sql
WITH category_orders AS (
    SELECT DISTINCT
        o.order_id
    FROM public.orders o
    JOIN public.order_items oi
        ON o.order_id = oi.order_id
    JOIN public.products p
        ON oi.product_id = p.product_id
    LEFT JOIN public.product_category_name_translation pct
        ON p.product_category_name = pct.product_category_name
    WHERE o.order_status = 'delivered'
      AND COALESCE(pct.product_category_name_english, p.product_category_name)
          = 'watches_gifts'
),
order_values AS (
    SELECT
        co.order_id,
        SUM(oi.price) AS basket_product_value
    FROM category_orders co
    JOIN public.order_items oi
        ON co.order_id = oi.order_id
    GROUP BY co.order_id
)
SELECT
    COUNT(*) AS delivered_orders_containing_watches_gifts,
    ROUND(AVG(basket_product_value), 2) AS average_basket_product_value
FROM order_values;
```

**Validated result:** Approximately 5,495 delivered orders containing Watches & Gifts; average full-basket product value = R$213.00. This is the average basket value for orders containing the category, not the average price of an individual item.

## Business Insight Summary

| Finding | Business interpretation | Suggested action |
|---|---|---|
| Approximately 141% Jan–Aug sales growth | Delivered sales rose substantially year over year | Identify and repeat successful sales drivers |
| Top 3 states contribute 63.38% | Revenue is geographically concentrated | Protect service in leading markets and explore other states |
| Top 5 categories contribute 40.37% | A limited set of categories drives a large share of sales | Improve stock planning and targeted promotions |
| Repeat customer rate is 3.00% | Repeat purchasing is low in the observed dataset | Test retention and loyalty initiatives |
| Late delivery rate is 8.11% | Some delivered orders missed their estimated date | Monitor logistics and investigate delays |
| Freight burden is 16.63% | Freight is material compared with product sales | Review shipping costs and high-burden states |
