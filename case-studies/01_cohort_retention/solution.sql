-- ============================================================
-- CASE STUDY 01: Cohort Retention Analysis
-- PostgreSQL syntax
-- ============================================================

-- SCHEMA
CREATE TABLE orders (
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    revenue      NUMERIC(10,2) NOT NULL
);

INSERT INTO orders (customer_id, order_date, revenue) VALUES
(1,  '2023-01-05', 120.00), (2,  '2023-01-12', 85.00),
(3,  '2023-01-18', 200.00), (4,  '2023-02-03', 95.00),
(1,  '2023-02-14', 60.00),  (2,  '2023-03-01', 110.00),
(1,  '2023-03-22', 75.00),  (3,  '2023-04-10', 180.00),
(5,  '2023-01-25', 140.00), (5,  '2023-02-28', 90.00),
(5,  '2023-04-15', 55.00),  (6,  '2023-02-07', 300.00),
(6,  '2023-03-19', 250.00), (7,  '2023-03-05', 70.00),
(7,  '2023-05-11', 95.00),  (8,  '2023-01-30', 160.00);

-- ============================================================
-- STEP 1: assign each customer their cohort month
-- (month of their very first order)
-- ============================================================
WITH cohort AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date))::DATE AS cohort_month
    FROM orders
    GROUP BY customer_id
),

-- ============================================================
-- STEP 2: for every order, calculate how many months
-- after cohort_month it was placed (period index)
-- ============================================================
activity AS (
    SELECT
        o.customer_id,
        c.cohort_month,
        DATE_TRUNC('month', o.order_date)::DATE AS order_month,
        (DATE_PART('year', o.order_date) - DATE_PART('year', c.cohort_month)) * 12
        + (DATE_PART('month', o.order_date) - DATE_PART('month', c.cohort_month))
        AS period
    FROM orders o
    JOIN cohort c ON o.customer_id = c.customer_id
),

-- ============================================================
-- STEP 3: count distinct active customers per cohort + period
-- ============================================================
cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) AS total_customers
    FROM activity
    WHERE period = 0
    GROUP BY cohort_month
),

retention_raw AS (
    SELECT
        cohort_month,
        period,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM activity
    GROUP BY cohort_month, period
)

-- ============================================================
-- STEP 4: join and calculate retention rate
-- ============================================================
SELECT
    r.cohort_month,
    r.period,
    r.active_customers,
    s.total_customers,
    ROUND(100.0 * r.active_customers / s.total_customers, 1) AS retention_pct
FROM retention_raw r
JOIN cohort_size s ON r.cohort_month = s.cohort_month
ORDER BY r.cohort_month, r.period;