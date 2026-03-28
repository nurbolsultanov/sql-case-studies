# SQL Case Studies

**Author:** Nurbol Sultanov | [LinkedIn](https://www.linkedin.com/in/nurbolsultanov/) | [GitHub](https://github.com/nurbolsultanov)

---

Ever since I started working with real business data, I have been noticing that most analytical problems - whether in retail, finance, or logistics - are coming down to the same handful of SQL patterns. This repository is a collection of five case studies covering the techniques that I consider most indispensable for serious data work: window functions, ranking, time-series calculations, and customer analytics.

Each case study includes a realistic business problem, full schema with sample data, a clean PostgreSQL solution, and an explanation of every step.

---

## Case Studies

| # | Topic | Difficulty | Key Concepts |
|---|-------|-----------|-------------|
| [01](case-studies/01_cohort_retention/) | Cohort Retention Analysis | Medium | `DATE_TRUNC` · `CTEs` · `Window Functions` |
| [02](case-studies/02_top_n_per_group/) | Top N Per Group | Medium | `RANK` · `ROW_NUMBER` · `DENSE_RANK` · `PARTITION BY` |
| [03](case-studies/03_running_totals/) | Running Totals & Moving Averages | Medium | `SUM OVER` · `LAG` · `ROWS BETWEEN` |
| [04](case-studies/04_gap_and_island/) | Gap and Island Problem | Hard | `ROW_NUMBER` · Date Arithmetic · `CTEs` |
| [05](case-studies/05_customer_ltv/) | Customer Lifetime Value | Hard | `CTEs` · `FILTER` · `NULLIF` · `RANK OVER` |

---

## How to Run

**Requirements:** PostgreSQL 12+

```sql
-- Option 1: psql command line
psql -U your_user -d your_db -f case-studies/01_cohort_retention/solution.sql

-- Option 2: copy-paste into any PostgreSQL client
-- (DBeaver, DataGrip, pgAdmin, TablePlus)
```

Each solution.sql file is self-contained - it creates the table, inserts sample data, and runs the query. You can run it on any empty PostgreSQL database.

---

## Stack

- **PostgreSQL 12+**
- Standard ANSI SQL with PostgreSQL-specific extensions where noted

---

## Related Projects

- [Vantage Credit Partners — Credit Risk Dashboard](https://github.com/nurbolsultanov/vantage-credit-risk-dashboard)
- [Clarté Commerce — Customer Segmentation & Churn](https://github.com/nurbolsultanov/clarte-commerce-customer-analysis)
- [Nexus Payments — Fraud Detection](https://github.com/nurbolsultanov/nexus-fraud-detection)