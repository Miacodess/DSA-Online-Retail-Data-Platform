<<<<<<< HEAD
=====================================================
=======
--=====================================================
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- Online Retail Data Platform
-- Business Analysis Queries
-- =====================================================

-- =====================================================
-- Question 1
-- Monthly revenue and comparison with previous month
<<<<<<< HEAD
=======
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so trends reflect valid, non-reversed sales.
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- =====================================================

WITH monthly_revenue AS (
    SELECT
<<<<<<< HEAD
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount) AS revenue
    FROM staging.orders
    GROUP BY 1
)

SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
    revenue - LAG(revenue) OVER (ORDER BY month) AS revenue_difference
FROM monthly_revenue
ORDER BY month;
=======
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
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7

-- Interpretation:
-- Shows monthly revenue trends and month-over-month growth.


-- =====================================================
-- Question 2
-- Top 5 products by revenue within each category
<<<<<<< HEAD
=======
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so product rankings reflect valid, non-reversed sales.

>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- =====================================================

WITH product_revenue AS (
    SELECT
        p.category_name,
        p.product_name,
<<<<<<< HEAD
        SUM(
            oi.quantity *
            oi.unit_price *
            (1 - COALESCE(oi.discount_pct,0) / 100.0)
        ) AS revenue
    FROM staging.order_items oi
    JOIN staging.products p
        ON oi.product_id = p.product_id
=======
        SUM(f.line_amount) AS revenue
    FROM analytics.fct_order_items f
    JOIN analytics.dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_status NOT IN ('cancelled', 'refunded')
       AND NOT f.is_future_dated
       AND NOT f.has_invalid_quantity
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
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
<<<<<<< HEAD
=======
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- so customer spend reflects valid, non-reversed purchases.
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- =====================================================

WITH customer_ltv AS (
    SELECT
<<<<<<< HEAD
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(o.total_amount) AS lifetime_value
    FROM staging.customers c
    JOIN staging.orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        customer_name
)

SELECT
    customer_id,
    customer_name,
    lifetime_value,
    CASE
        WHEN lifetime_value >= 5000 THEN 'Gold'
        WHEN lifetime_value >= 1000 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customer_ltv
ORDER BY lifetime_value DESC;

-- Interpretation:
-- Segments customers based on their total historical spend.
=======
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
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7


-- =====================================================
-- Question 4
-- Payment success rate by payment method
<<<<<<< HEAD
=======
-- Excluded: none in WHERE so all payment attempts in
-- fct_payments are visible; denominator counts only
-- resolved (successful or failed) payments via FILTER.
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- =====================================================

SELECT
    payment_method,
    COUNT(*) AS total_payments,
<<<<<<< HEAD
    SUM(
        CASE
            WHEN LOWER(payment_status) = 'successful'
            THEN 1
            ELSE 0
        END
    ) AS successful_payments,
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN LOWER(payment_status) = 'successful'
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS success_rate_pct
FROM staging.payments
GROUP BY payment_method
ORDER BY success_rate_pct DESC;

-- Interpretation:
-- Measures how reliable each payment method is.
=======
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
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7


-- =====================================================
-- Question 5
-- New versus returning customers each month
<<<<<<< HEAD
=======
-- Excluded: orders in 'cancelled' or 'refunded' status,
-- future-dated orders, and rows with invalid quantities
-- in both the first-order CTE and main query so cohorts
-- are based on valid orders.
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
-- =====================================================

WITH first_orders AS (
    SELECT
<<<<<<< HEAD
        customer_id,
        MIN(order_date) AS first_order_date
    FROM staging.orders
    GROUP BY customer_id
)

SELECT
    DATE_TRUNC('month', o.order_date) AS month,

    COUNT(
        DISTINCT CASE
            WHEN DATE_TRUNC('month', o.order_date)
               = DATE_TRUNC('month', f.first_order_date)
            THEN o.customer_id
=======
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
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
        END
    ) AS new_customers,

    COUNT(
        DISTINCT CASE
<<<<<<< HEAD
            WHEN DATE_TRUNC('month', o.order_date)
               <> DATE_TRUNC('month', f.first_order_date)
            THEN o.customer_id
        END
    ) AS returning_customers

FROM staging.orders o
JOIN first_orders f
    ON o.customer_id = f.customer_id

=======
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
>>>>>>> db58b0b5073357af36d7ae3671798217c6d38ba7
GROUP BY 1
ORDER BY 1;

-- Interpretation:
-- Compares customer acquisition versus retention over time.