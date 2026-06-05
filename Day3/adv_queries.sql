WITH customer_totals AS (
    SELECT
        customer_id,
        customer_name,
        SUM(transaction_amount) AS total_spent
    FROM transactions
    GROUP BY customer_id, customer_name
)
SELECT * FROM customer_totals
WHERE total_spent > 50000
ORDER BY total_spent DESC;


-- Query 2: CTE — monthly revenue summary
WITH monthly_revenue AS (
    SELECT
        EXTRACT(MONTH FROM transaction_date) AS month,
        SUM(transaction_amount)              AS revenue
    FROM transactions
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(revenue / SUM(revenue) OVER () * 100, 2) AS revenue_pct
FROM monthly_revenue
ORDER BY month;


-- Query 3: Chained CTEs — completed transactions above category average
WITH category_avg AS (
    SELECT category, AVG(transaction_amount) AS avg_amount
    FROM transactions
    GROUP BY category
),
high_value AS (
    SELECT t.transaction_id, t.customer_name, t.category, t.transaction_amount
    FROM transactions t
    JOIN category_avg c USING (category)
    WHERE t.transaction_amount > c.avg_amount
      AND t.status = 'Completed'
)
SELECT * FROM high_value
ORDER BY transaction_amount DESC;
-- ============================================================

-- Query 4: ROW_NUMBER — rank transactions per customer by amount
SELECT
    customer_name,
    transaction_amount,
    transaction_date,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY transaction_amount DESC
    ) AS rank_in_customer
FROM transactions;


-- Query 5: RANK — overall transaction rank by amount
SELECT
    transaction_id,
    customer_name,
    transaction_amount,
    RANK()       OVER (ORDER BY transaction_amount DESC) AS rank,
    DENSE_RANK() OVER (ORDER BY transaction_amount DESC) AS dense_rank
FROM transactions;


-- Query 6: LAG / LEAD — compare each transaction to previous one
SELECT
    customer_name,
    transaction_date,
    transaction_amount,
    LAG(transaction_amount)  OVER (PARTITION BY customer_id ORDER BY transaction_date) AS prev_amount,
    LEAD(transaction_amount) OVER (PARTITION BY customer_id ORDER BY transaction_date) AS next_amount
FROM transactions;


-- Query 7: SUM OVER — running total of transactions by date
SELECT
    transaction_date,
    transaction_amount,
    SUM(transaction_amount) OVER (
        ORDER BY transaction_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM transactions;


-- Query 8: AVG OVER — moving average (3-row window)
SELECT
    transaction_date,
    transaction_amount,
    ROUND(AVG(transaction_amount) OVER (
        ORDER BY transaction_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3
FROM transactions;
-- Query 9: Classify transactions by amount size
SELECT
    transaction_id,
    customer_name,
    transaction_amount,
    CASE
        WHEN transaction_amount >= 100000 THEN 'High Value'
        WHEN transaction_amount >= 30000  THEN 'Mid Value'
        ELSE                                   'Low Value'
    END AS value_segment
FROM transactions
ORDER BY transaction_amount DESC;


-- Query 10: Pivot — count transactions per category using CASE WHEN
SELECT
    COUNT(CASE WHEN category = 'Investment'     THEN 1 END) AS investments,
    COUNT(CASE WHEN category = 'Salary'         THEN 1 END) AS salaries,
    COUNT(CASE WHEN category = 'Loan Repayment' THEN 1 END) AS loan_repayments,
    COUNT(CASE WHEN category = 'Savings'        THEN 1 END) AS savings,
    COUNT(CASE WHEN category = 'Utility'        THEN 1 END) AS utilities
FROM transactions;


-- Query 11: CASE WHEN inside ORDER BY — prioritise Pending first
SELECT
    transaction_id,
    customer_name,
    status,
    transaction_amount
FROM transactions
ORDER BY
    CASE status
        WHEN 'Pending'   THEN 1
        WHEN 'Failed'    THEN 2
        WHEN 'Completed' THEN 3
    END;