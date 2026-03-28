# Case Study 03 — Running Totals & Moving Averages

**Difficulty:** Medium  
**Topics:** `SUM OVER` · `AVG OVER` · `LAG` · `ROWS BETWEEN` · `UNBOUNDED PRECEDING`

---

## Business Problem

Ever since dashboards became a standard tool for business reporting, analysts are constantly asked to show not just "what happened today" but "how are we trending." A single day revenue number is almost meaningless without context - is it above last week average? Are we accelerating or slowing down? Running totals and moving averages are the two most indispensable calculations for answering these questions.

---

## Schema

```sql
CREATE TABLE daily_revenue (
    revenue_date  DATE PRIMARY KEY,
    revenue       NUMERIC(10,2) NOT NULL
);
```

---

## Window Frame Syntax — Key Concepts

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  -- running total
ROWS BETWEEN 6 PRECEDING AND CURRENT ROW          -- 7-day window
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING -- whole partition
```

The `ROWS` clause defines exactly which rows are included in the window calculation. Most analysts know `PARTITION BY` and `ORDER BY` but do not know `ROWS BETWEEN` - this is what separates intermediate from advanced SQL.

---

## Approach

| Calculation | Window Frame | Function |
|------------|-------------|----------|
| Running total | UNBOUNDED PRECEDING → CURRENT ROW | `SUM` |
| 7-day moving avg | 6 PRECEDING → CURRENT ROW | `AVG` |
| Day-over-day change | N/A | `LAG(revenue, 1)` |
| Cumulative avg | UNBOUNDED PRECEDING → CURRENT ROW | `AVG` |

---

## Expected Output (sample)

| revenue_date | revenue | running_total | moving_avg_7d | dod_change | dod_pct |
|-------------|---------|--------------|--------------|-----------|---------|
| 2024-01-01 | 1200.00 | 1200.00 | 1200.00 | null | null |
| 2024-01-02 | 850.00 | 2050.00 | 1025.00 | -350.00 | -29.2 |
| 2024-01-03 | 2100.00 | 4150.00 | 1383.33 | 1250.00 | 147.1 |
| 2024-01-07 | 1100.00 | 9550.00 | 1221.43 | 500.00 | 83.3 |
| 2024-01-08 | 1900.00 | 11450.00 | 1328.57 | 800.00 | 72.7 |

---

## Real-World Application

Revenue trend dashboards, inventory depletion tracking, financial forecasting baselines, anomaly detection (flagging days where revenue drops more than 2 standard deviations below moving average), and cohort spend curves.

---

## How to Run

```sql
-- 1. Create table and insert sample data (top of solution.sql)
-- 2. Run the full query
-- PostgreSQL 12+
```