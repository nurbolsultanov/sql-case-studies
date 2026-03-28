# Case Study 02 — Top N Per Group

**Difficulty:** Medium  
**Topics:** `RANK` · `ROW_NUMBER` · `DENSE_RANK` · `PARTITION BY` · `CTEs`

---

## Business Problem

Nowadays almost every business reporting task requires finding top performers within categories - top 3 sales reps per region, top 5 products per category, highest spending customers per segment. Whether you are building a leaderboard or flagging underperformers, the solution always comes down to one pattern: rank within partition, then filter.

The tricky part is choosing between RANK, ROW_NUMBER, and DENSE_RANK - and most candidates at interviews do not know the difference until it breaks their query.

---

## Schema

```sql
CREATE TABLE sales (
    sale_id     SERIAL PRIMARY KEY,
    rep_name    VARCHAR(50) NOT NULL,
    region      VARCHAR(50) NOT NULL,
    sale_date   DATE NOT NULL,
    amount      NUMERIC(10,2) NOT NULL
);
```

---

## Key Difference: RANK vs ROW_NUMBER vs DENSE_RANK

| Function | Handles Ties | Gap After Tie |
|----------|-------------|---------------|
| `ROW_NUMBER` | No - always unique | N/A |
| `RANK` | Yes - same rank | Yes - skips next |
| `DENSE_RANK` | Yes - same rank | No - continuous |

Use `ROW_NUMBER` when you need exactly N rows regardless of ties.  
Use `RANK` or `DENSE_RANK` when tied values should share a position.

---

## Approach

| Step | What it does |
|------|-------------|
| CTE `rep_totals` | Aggregates total sales per rep per region |
| CTE `ranked` | Applies all three ranking functions for comparison |
| Final SELECT | Filters to top 3 per region using `rnk <= 3` |

---

## Expected Output (sample)

| region | rep_name | total_sales | rnk | rn | dense_rnk |
|--------|---------|------------|-----|----|-----------|
| East | Grace | 18000.00 | 1 | 1 | 1 |
| East | Jack | 16000.00 | 2 | 2 | 2 |
| East | Hank | 13000.00 | 3 | 3 | 3 |
| South | Olivia | 19000.00 | 1 | 1 | 1 |
| West | Carol | 15000.00 | 1 | 1 | 1 |

---

## Real-World Application

Sales leaderboards, product category rankings, customer tier assignments, finding the most recent record per user (deduplication), identifying top N anomalies per group in fraud detection pipelines.

---

## How to Run

```sql
-- 1. Create table and insert sample data (top of solution.sql)
-- 2. Run the full query
-- PostgreSQL 12+
```