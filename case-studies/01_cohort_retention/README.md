# Case Study 01 — Cohort Retention Analysis

**Difficulty:** Medium  
**Topics:** `DATE_TRUNC` · `CTEs` · `Window Functions` · `Aggregations`

---

## Business Problem

Even though a company is acquiring new customers every month, it's revenue can be declining - this is the classic situation when acquisition "is covering up" the churn underneath. Cohort retention analysis answers one simple question: of all customers who made their first purchase in month X, how many of them came back in month X+1, X+2, X+3?

Without this analysis, a marketing team can be celebrating growing acquisition numbers while losing 60% of its base silently.

---

## Schema

```sql
CREATE TABLE orders (
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    revenue      NUMERIC(10,2) NOT NULL
);
```

---

## Approach

| Step | What it does |
|------|-------------|
| CTE `cohort` | Finds each customer's first order month |
| CTE `activity` | Calculates period index (months since cohort) for every order |
| CTE `cohort_size` | Counts customers in each cohort at period 0 |
| CTE `retention_raw` | Counts active customers per cohort per period |
| Final SELECT | Joins everything and calculates retention % |

---

## Expected Output (sample)

| cohort_month | period | active_customers | total_customers | retention_pct |
|-------------|--------|-----------------|----------------|--------------|
| 2023-01-01 | 0 | 4 | 4 | 100.0 |
| 2023-01-01 | 1 | 2 | 4 | 50.0 |
| 2023-01-01 | 2 | 2 | 4 | 50.0 |
| 2023-01-01 | 3 | 1 | 4 | 25.0 |
| 2023-02-01 | 0 | 3 | 3 | 100.0 |
| 2023-02-01 | 1 | 2 | 3 | 66.7 |

---

## Real-World Application

Used in e-commerce, SaaS, and subscription businesses to measure product stickiness, identify which acquisition channels bring retained users vs one-time buyers, and set realistic LTV assumptions for financial models.

---

## How to Run

```sql
-- 1. Create table and insert sample data (top of solution.sql)
-- 2. Run the full query
-- PostgreSQL 12+
```