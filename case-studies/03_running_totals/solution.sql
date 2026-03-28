-- ============================================================
-- CASE STUDY 03: Running Totals & Moving Averages
-- PostgreSQL syntax
-- ============================================================

-- SCHEMA
CREATE TABLE daily_revenue (
    revenue_date  DATE PRIMARY KEY,
    revenue       NUMERIC(10,2) NOT NULL
);

INSERT INTO daily_revenue (revenue_date, revenue) VALUES
('2024-01-01', 1200.00), ('2024-01-02', 850.00),
('2024-01-03', 2100.00), ('2024-01-04', 950.00),
('2024-01-05', 1750.00), ('2024-01-06', 600.00),
('2024-01-07', 1100.00), ('2024-01-08', 1900.00),
('2024-01-09', 2300.00), ('2024-01-10', 800.00),
('2024-01-11', 1400.00), ('2024-01-12', 1650.00),
('2024-01-13', 2200.00), ('2024-01-14', 980.00),
('2024-01-15', 1500.00), ('2024-01-16', 750.00),
('2024-01-17', 1850.00), ('2024-01-18', 2100.00),
('2024-01-19', 1200.00), ('2024-01-20', 900.00),
('2024-01-21', 1650.00), ('2024-01-22', 2400.00),
('2024-01-23', 1100.00), ('2024-01-24', 1750.00),
('2024-01-25', 2000.00), ('2024-01-26', 850.00),
('2024-01-27', 1300.00), ('2024-01-28', 1950.00),
('2024-01-29', 2250.00), ('2024-01-30', 1100.00);

-- ============================================================
-- RUNNING TOTAL + 7-DAY MOVING AVERAGE + DAY-OVER-DAY CHANGE
-- ============================================================
SELECT
    revenue_date,
    revenue,

    -- running total from day 1
    SUM(revenue) OVER (
        ORDER BY revenue_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total,

    -- 7-day moving average (current day + 6 preceding)
    ROUND(AVG(revenue) OVER (
        ORDER BY revenue_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_7d,

    -- day-over-day change
    revenue - LAG(revenue, 1) OVER (ORDER BY revenue_date) AS dod_change,

    -- day-over-day change %
    ROUND(100.0 * (revenue - LAG(revenue, 1) OVER (ORDER BY revenue_date))
          / NULLIF(LAG(revenue, 1) OVER (ORDER BY revenue_date), 0), 1) AS dod_pct,

    -- 30-day cumulative avg (expanding window)
    ROUND(AVG(revenue) OVER (
        ORDER BY revenue_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS cumulative_avg

FROM daily_revenue
ORDER BY revenue_date;