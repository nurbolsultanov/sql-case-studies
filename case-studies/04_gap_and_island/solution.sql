-- ============================================================
-- CASE STUDY 04: Gap and Island Problem
-- PostgreSQL syntax
-- ============================================================

-- SCHEMA
CREATE TABLE user_logins (
    user_id     INT NOT NULL,
    login_date  DATE NOT NULL,
    PRIMARY KEY (user_id, login_date)
);

INSERT INTO user_logins (user_id, login_date) VALUES
(1, '2024-01-01'), (1, '2024-01-02'), (1, '2024-01-03'),
(1, '2024-01-07'), (1, '2024-01-08'),
(1, '2024-01-12'),
(2, '2024-01-01'), (2, '2024-01-02'),
(2, '2024-01-05'), (2, '2024-01-06'), (2, '2024-01-07'),
(2, '2024-01-10'), (2, '2024-01-11'), (2, '2024-01-12'), (2, '2024-01-13'),
(3, '2024-01-03'),
(3, '2024-01-08'), (3, '2024-01-09'), (3, '2024-01-10');

-- ============================================================
-- GOAL: find each consecutive login streak per user
-- (island = consecutive days, gap = break in sequence)
-- ============================================================

-- ============================================================
-- THE CLASSIC TRICK:
-- For consecutive dates, (date - ROW_NUMBER()) is constant.
-- When there is a gap, the difference changes.
-- This groups consecutive dates into the same "island".
-- ============================================================
WITH numbered AS (
    SELECT
        user_id,
        login_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
    FROM user_logins
),

islands AS (
    SELECT
        user_id,
        login_date,
        -- subtract row number from date to get island group key
        (login_date - CAST(rn AS INT)) AS island_key
    FROM numbered
)

SELECT
    user_id,
    MIN(login_date)                        AS streak_start,
    MAX(login_date)                        AS streak_end,
    COUNT(*)                               AS streak_length,
    MAX(login_date) - MIN(login_date) + 1  AS days_span
FROM islands
GROUP BY user_id, island_key
ORDER BY user_id, streak_start;