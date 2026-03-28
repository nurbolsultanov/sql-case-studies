Example for user 1:

| login_date | rn | date - rn | island_key |
|-----------|----|-----------|-----------| 
| 2024-01-01 | 1 | Dec 31 | Dec 31 |
| 2024-01-02 | 2 | Dec 31 | Dec 31 |
| 2024-01-03 | 3 | Dec 31 | Dec 31 |
| 2024-01-07 | 4 | Jan 03 | Jan 03 ← new island |
| 2024-01-08 | 5 | Jan 03 | Jan 03 |

---

## Approach

| Step | What it does |
|------|-------------|
| CTE `numbered` | Assigns row number per user ordered by date |
| CTE `islands` | Subtracts rn from date to get island group key |
| Final SELECT | Groups by island key to get streak start, end, length |

---

## Expected Output

| user_id | streak_start | streak_end | streak_length | days_span |
|---------|-------------|-----------|--------------|-----------|
| 1 | 2024-01-01 | 2024-01-03 | 3 | 3 |
| 1 | 2024-01-07 | 2024-01-08 | 2 | 2 |
| 1 | 2024-01-12 | 2024-01-12 | 1 | 1 |
| 2 | 2024-01-01 | 2024-01-02 | 2 | 2 |
| 2 | 2024-01-05 | 2024-01-07 | 3 | 3 |
| 2 | 2024-01-10 | 2024-01-13 | 4 | 4 |
| 3 | 2024-01-03 | 2024-01-03 | 1 | 1 |
| 3 | 2024-01-08 | 2024-01-10 | 3 | 3 |

---

## Real-World Application

User engagement streak analysis (Duolingo-style streaks), detecting server downtime windows from monitoring logs, finding consecutive days of stock price increases, identifying uninterrupted subscription periods, flagging gaps in sensor data pipelines.

---

## How to Run

```sql
-- 1. Create table and insert sample data (top of solution.sql)
-- 2. Run the full query
-- PostgreSQL 12+
```