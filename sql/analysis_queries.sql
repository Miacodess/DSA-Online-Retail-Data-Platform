=====================================================
-- Online Retail Data Platform
-- Business Analysis Queries
-- =====================================================

-- =====================================================
-- Question 1
-- Monthly revenue and comparison with previous month
-- =====================================================

WITH monthly_revenue AS (
    SELECT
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

-- Interpretation:
-- Shows monthly revenue trends and month-over-month growth.


-- =====================================================
-- Question 2
-- Top 5 products by revenue within each category
-- =====================================================

WITH product_revenue AS (
    SELECT
        p.category_name,
        p.product_name,
        SUM(
            oi.quantity *
            oi.unit_price *
            (1 - COALESCE(oi.discount_pct,0) / 100.0)
        ) AS revenue
    FROM staging.order_items oi
    JOIN staging.products p
        ON oi.product_id = p.product_id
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
-- =====================================================

WITH customer_ltv AS (
    SELECT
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


-- =====================================================
-- Question 4
-- Payment success rate by payment method
-- =====================================================

SELECT
    payment_method,
    COUNT(*) AS total_payments,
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


-- =====================================================
-- Question 5
-- New versus returning customers each month
-- =====================================================

WITH first_orders AS (
    SELECT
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
        END
    ) AS new_customers,

    COUNT(
        DISTINCT CASE
            WHEN DATE_TRUNC('month', o.order_date)
               <> DATE_TRUNC('month', f.first_order_date)
            THEN o.customer_id
        END
    ) AS returning_customers

FROM staging.orders o
JOIN first_orders f
    ON o.customer_id = f.customer_id

GROUP BY 1
ORDER BY 1;

-- Interpretation:
-- Compares customer acquisition versus retention over time.