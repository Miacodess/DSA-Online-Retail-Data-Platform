--=====================================================
-- Online Retail Data Platform
-- Business Analysis Queries
-- =====================================================

-- =====================================================
-- Question 1
-- Monthly revenue and comparison with previous month
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so trends reflect valid, non-reversed sales.
-- =====================================================

WITH monthly_revenue AS (
    SELECT
        d.year,
        d.month,
        SUM(f.line_amount) AS revenue
    FROM analytics.fct_order_items f
    JOIN analytics.dim_dates d
        ON f.order_date_key = d.date_key
    WHERE f.order_status NOT IN ('cancelled', 'refunded')
       AND NOT f.is_future_dated
       AND NOT f.has_invalid_quantity
    GROUP BY
        d.year,
        d.month
)

SELECT
    year,
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY  year,month) AS previous_month_revenue,
    revenue - LAG(revenue) OVER (ORDER BY year, month) AS revenue_difference
FROM monthly_revenue
ORDER BY year, month;

-- Interpretation:
-- Shows monthly revenue trends and month-over-month growth.


-- =====================================================
-- Question 2
-- Top 5 products by revenue within each category
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so product rankings reflect valid, non-reversed sales.

-- =====================================================

WITH product_revenue AS (
    SELECT
        p.category_name,
        p.product_name,
        SUM(f.line_amount) AS revenue
    FROM analytics.fct_order_items f
    JOIN analytics.dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_status NOT IN ('cancelled', 'refunded')
       AND NOT f.is_future_dated
       AND NOT f.has_invalid_quantity
    GROUP BY
        p.category_name,
        p.product_name
)

SELECT *
FROM (
    SELECT
        category_name,
        product_name,
        revenue,
        RANK() OVER (
            PARTITION BY category_name
            ORDER BY revenue DESC
        ) AS product_rank
    FROM product_revenue
) ranked_products
WHERE product_rank <= 5
ORDER BY category_name, product_rank;

-- Interpretation:
-- Identifies the highest revenue-generating products in each category.


-- =====================================================
-- Question 3
-- Customer lifetime value and customer tier
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so customer spend reflects valid, non-reversed purchases.
-- =====================================================

WITH customer_ltv AS (
    SELECT
        c.customer_key,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(f.line_amount) AS lifetime_value
    FROM analytics.fct_order_items f
    JOIN analytics.dim_customers c
        ON f.customer_key = c.customer_key
    WHERE f.order_status NOT IN ('cancelled', 'refunded')
      AND NOT f.is_future_dated
      AND NOT f.has_invalid_quantity
    GROUP BY
        c.customer_key,
        c.first_name,
        customer_name
),

tiered_customers AS (
SELECT
    customer_key,
    customer_name,
    lifetime_value,
    NTILE(3) OVER (ORDER BY lifetime_value DESC) AS tier_band
    FROM customer_ltv
)

SELECT
    customer_key,
    customer_name,
    lifetime_value,
    CASE tier_band
        WHEN 1 THEN 'Gold'
        WHEN 2 THEN 'Silver'
        WHEN 3 THEN 'Bronze'
    END AS customer_tier
FROM tiered_customers
ORDER BY lifetime_value DESC;

-- Interpretation:
-- Segments customers into thirds (Gold, Silver, Bronze) based on their total historical spend.


-- =====================================================
-- Question 4
-- Payment success rate by payment method
-- Excluded: none in WHERE so all payment attempts in
-- fct_payments are visible; denominator counts only
-- resolved (successful or failed) payments via FILTER.
-- =====================================================

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (WHERE LOWER(payment_status) = 'successful') AS successful_payments,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE LOWER(payment_status) = 'successful')
        / NULLIF(
            COUNT(*) FILTER (WHERE LOWER(payment_status) IN ('successful', 'failed')),
            0
        ),
        2
    ) AS success_rate_pct
FROM analytics.fct_payments
GROUP BY payment_method
ORDER BY success_rate_pct DESC;
-- Interpretation:
-- Measures how reliable each payment method is across resolved payments.


-- =====================================================
-- Question 5
-- New versus returning customers each month
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- in both the first-order CTE and main query so cohorts
-- are based on valid orders.
-- =====================================================

WITH first_orders AS (
    SELECT
        f.customer_key,
        MIN(d.full_date) AS first_order_date
    FROM analytics.fct_order_items f
    JOIN analytics.dim_dates d
        ON f.order_date_key = d.date_key
    WHERE f.order_status NOT IN ('cancelled', 'refunded')
      AND NOT f.is_future_dated
      AND NOT f.has_invalid_quantity
    GROUP BY f.customer_key
)

SELECT
    DATE_TRUNC('month', d.full_date) AS month,

    COUNT(
        DISTINCT CASE
            WHEN DATE_TRUNC('month', d.full_date)
               = DATE_TRUNC('month', fo.first_order_date)
            THEN f.customer_key
        END
    ) AS new_customers,

    COUNT(
        DISTINCT CASE
            WHEN DATE_TRUNC('month', d.full_date)
               <> DATE_TRUNC('month', fo.first_order_date)
            THEN f.customer_key
        END
    ) AS returning_customers

FROM analytics.fct_order_items f
JOIN analytics.dim_dates d
    ON f.order_date_key = d.date_key
JOIN first_orders fo
    ON f.customer_key = fo.customer_key
WHERE f.order_status NOT IN ('cancelled', 'refunded')
  AND NOT f.is_future_dated
  AND NOT f.has_invalid_quantity
GROUP BY 1
ORDER BY 1;

-- Interpretation:
-- Compares customer acquisition versus retention over time.