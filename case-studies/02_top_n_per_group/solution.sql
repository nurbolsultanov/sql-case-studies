-- ============================================================
-- CASE STUDY 02: Top N Per Group
-- PostgreSQL syntax
-- ============================================================

-- SCHEMA
CREATE TABLE sales (
    sale_id     SERIAL PRIMARY KEY,
    rep_name    VARCHAR(50) NOT NULL,
    region      VARCHAR(50) NOT NULL,
    sale_date   DATE NOT NULL,
    amount      NUMERIC(10,2) NOT NULL
);

INSERT INTO sales (rep_name, region, sale_date, amount) VALUES
('Alice',   'West',  '2024-01-05', 12000.00),
('Bob',     'West',  '2024-01-08', 9500.00),
('Carol',   'West',  '2024-01-12', 15000.00),
('Dave',    'West',  '2024-01-15', 8000.00),
('Eve',     'West',  '2024-01-20', 11000.00),
('Frank',   'East',  '2024-01-03', 7000.00),
('Grace',   'East',  '2024-01-09', 18000.00),
('Hank',    'East',  '2024-01-11', 13000.00),
('Iris',    'East',  '2024-01-14', 9000.00),
('Jack',    'East',  '2024-01-22', 16000.00),
('Karen',   'South', '2024-01-06', 11500.00),
('Leo',     'South', '2024-01-10', 8500.00),
('Mia',     'South', '2024-01-13', 14000.00),
('Ned',     'South', '2024-01-18', 6000.00),
('Olivia',  'South', '2024-01-25', 19000.00);

-- ============================================================
-- RANK vs ROW_NUMBER vs DENSE_RANK — key differences:
--
-- ROW_NUMBER : 1,2,3,4   — no ties, always unique
-- RANK       : 1,2,2,4   — ties get same rank, next skipped
-- DENSE_RANK : 1,2,2,3   — ties get same rank, next NOT skipped
-- ============================================================

-- TOP 3 REPS PER REGION by total sales amount
WITH rep_totals AS (
    SELECT
        region,
        rep_name,
        SUM(amount) AS total_sales
    FROM sales
    GROUP BY region, rep_name
),

ranked AS (
    SELECT
        region,
        rep_name,
        total_sales,
        RANK()       OVER (PARTITION BY region ORDER BY total_sales DESC) AS rnk,
        ROW_NUMBER() OVER (PARTITION BY region ORDER BY total_sales DESC) AS rn,
        DENSE_RANK() OVER (PARTITION BY region ORDER BY total_sales DESC) AS dense_rnk
    FROM rep_totals
)

SELECT
    region,
    rep_name,
    total_sales,
    rnk,
    rn,
    dense_rnk
FROM ranked
WHERE rnk <= 3
ORDER BY region, rnk;