-- ============================================================
-- CASE STUDY 05: Customer Lifetime Value (LTV) Calculation
-- PostgreSQL syntax
-- ============================================================
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS customers;
-- SCHEMA
CREATE TABLE customers (
    customer_id    INT PRIMARY KEY,
    acquired_date  DATE NOT NULL,
    channel        VARCHAR(50) NOT NULL,
    segment        VARCHAR(50) NOT NULL
);

CREATE TABLE transactions (
    txn_id       SERIAL PRIMARY KEY,
    customer_id  INT NOT NULL,
    txn_date     DATE NOT NULL,
    amount       NUMERIC(10,2) NOT NULL,
    returned     BOOLEAN DEFAULT FALSE
);

INSERT INTO customers VALUES
(1, '2022-03-15', 'Organic',  'Premium'),
(2, '2022-05-22', 'Paid',     'Standard'),
(3, '2022-06-10', 'Organic',  'Premium'),
(4, '2022-08-01', 'Referral', 'Standard'),
(5, '2022-09-14', 'Paid',     'Premium'),
(6, '2023-01-05', 'Organic',  'Standard'),
(7, '2023-02-18', 'Referral', 'Premium'),
(8, '2023-04-22', 'Paid',     'Standard');

INSERT INTO transactions (customer_id, txn_date, amount, returned) VALUES
(1, '2022-03-20', 250.00, false), (1, '2022-06-15', 180.00, false),
(1, '2022-09-10', 320.00, false), (1, '2023-01-05', 150.00, false),
(1, '2023-06-20', 280.00, false), (1, '2023-11-15', 200.00, false),
(2, '2022-06-01', 120.00, false), (2, '2022-08-15', 95.00,  true),
(2, '2022-11-20', 140.00, false), (2, '2023-03-10', 110.00, false),
(3, '2022-06-25', 450.00, false), (3, '2022-10-30', 380.00, false),
(3, '2023-02-14', 420.00, false), (3, '2023-07-08', 510.00, false),
(3, '2023-12-01', 390.00, false),
(4, '2022-08-10', 85.00,  false), (4, '2022-10-05', 90.00,  false),
(5, '2022-09-20', 300.00, false), (5, '2023-01-15', 275.00, false),
(5, '2023-05-22', 310.00, false), (5, '2023-09-18', 290.00, false),
(6, '2023-01-15', 75.00,  false), (6, '2023-04-20', 88.00,  false),
(6, '2023-08-10', 92.00,  false),
(7, '2023-03-01', 520.00, false), (7, '2023-07-14', 480.00, false),
(7, '2023-11-22', 560.00, false),
(8, '2023-05-10', 65.00,  false), (8, '2023-09-15', 70.00,  true);

-- ============================================================
-- STEP 1: net revenue per customer (exclude returns)
-- ============================================================
WITH net_txns AS (
    SELECT
        customer_id,
        COUNT(*)                                    AS total_orders,
        COUNT(*) FILTER (WHERE returned = false)    AS completed_orders,
        SUM(amount) FILTER (WHERE returned = false) AS net_revenue,
        MIN(txn_date)                               AS first_purchase,
        MAX(txn_date)                               AS last_purchase
    FROM transactions
    GROUP BY customer_id
),

-- ============================================================
-- STEP 2: calculate customer lifespan in months
-- ============================================================
ltv_base AS (
    SELECT
        c.customer_id,
        c.channel,
        c.segment,
        c.acquired_date,
        n.total_orders,
        n.completed_orders,
        n.net_revenue,
        n.first_purchase,
        n.last_purchase,
        -- lifespan in months from acquisition to last purchase
        GREATEST(1,
            (DATE_PART('year', n.last_purchase) - DATE_PART('year', c.acquired_date)) * 12
            + (DATE_PART('month', n.last_purchase) - DATE_PART('month', c.acquired_date))
        ) AS lifespan_months,
        -- avg order value
        ROUND(n.net_revenue / NULLIF(n.completed_orders, 0), 2) AS aov,
        -- purchase frequency per month
        ROUND((n.completed_orders::NUMERIC
              / GREATEST(1,
                    (DATE_PART('year', n.last_purchase) - DATE_PART('year', c.acquired_date)) * 12
                    + (DATE_PART('month', n.last_purchase) - DATE_PART('month', c.acquired_date))
                ))::NUMERIC, 3) AS orders_per_month
    FROM customers c
    JOIN net_txns n ON c.customer_id = n.customer_id
)

-- ============================================================
-- STEP 3: final LTV + segment benchmarks
-- ============================================================
SELECT
    customer_id,
    channel,
    segment,
    net_revenue                                     AS historical_ltv,
    aov,
    orders_per_month,
    lifespan_months,
    -- projected 24-month LTV
    ROUND(aov * orders_per_month * 24, 2)           AS projected_ltv_24m,
    -- LTV rank within segment
    RANK() OVER (
        PARTITION BY segment
        ORDER BY net_revenue DESC
    )                                               AS ltv_rank_in_segment,
    -- avg LTV by channel
    ROUND(AVG(net_revenue) OVER (
        PARTITION BY channel
    ), 2)                                           AS avg_ltv_by_channel
FROM ltv_base
ORDER BY net_revenue DESC;