# Case Study 05 — Customer Lifetime Value (LTV) Calculation

**Difficulty:** Hard  
**Topics:** `CTEs` · `FILTER` · `DATE_PART` · `NULLIF` · `RANK OVER` · `AVG OVER` · `Joins`

---

## Business Problem

Nowadays every growth team is obsessed with CAC (customer acquisition cost) and LTV - but surprisingly few analysts know how to calculate LTV properly from raw transaction data. The common mistake is to sum up all revenue per customer and call it LTV. A real LTV calculation must account for returns, model purchase frequency, average order value, and project forward - otherwise it is just historical revenue with a fancy name.

---

## Schema

```sql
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
```

---

## LTV Formula Used

Projected LTV (24m) = AOV x Orders Per Month x 24
AOV              = net_revenue / completed_orders
Orders Per Month = completed_orders / lifespan_months
---

## Approach

| Step | What it does |
|------|-------------|
| CTE `net_txns` | Aggregates per customer - excludes returns using FILTER |
| CTE `ltv_base` | Joins customer metadata, calculates AOV, frequency, lifespan |
| Final SELECT | Projects 24m LTV, ranks within segment, benchmarks by channel |

---

## Key SQL Techniques

`FILTER (WHERE returned = false)` - cleaner than CASE WHEN for conditional aggregation.

`NULLIF(completed_orders, 0)` - prevents division by zero without CASE WHEN.

`GREATEST(1, lifespan_months)` - ensures minimum 1 month for new customers.

`AVG OVER (PARTITION BY channel)` - channel benchmark without a separate subquery.

---

## Expected Output (sample)

| customer_id | channel | segment | historical_ltv | aov | projected_ltv_24m | ltv_rank_in_segment |
|------------|---------|---------|---------------|-----|------------------|-------------------|
| 3 | Organic | Premium | 2150.00 | 430.00 | 4944.00 | 1 |
| 7 | Referral | Premium | 1560.00 | 520.00 | 5990.40 | 2 |
| 1 | Organic | Premium | 1380.00 | 230.00 | 1840.00 | 3 |
| 5 | Paid | Premium | 1175.00 | 293.75 | 2820.00 | 4 |

---

## Real-World Application

CAC vs LTV ratio analysis, customer segmentation for retention spend, pricing model validation, cohort LTV curves for investor reporting, identifying highest-value acquisition channels.

---

## How to Run

```sql
-- 1. Create tables and insert sample data (top of solution.sql)
-- 2. Run the full query
-- PostgreSQL 12+
```