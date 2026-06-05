SELECT customer_name, transaction_amount, transaction_date, category
FROM transactions
WHERE transaction_amount > 50000
  AND status = 'Completed'
ORDER BY transaction_amount DESC;
-- Q2: Transactions in Q1 2023
SELECT customer_name, category, transaction_amount, transaction_date
FROM transactions
WHERE transaction_date BETWEEN '2023-01-01' AND '2023-03-31'
ORDER BY transaction_date;
-- Q3: Revenue by category — only categories above ₹50,000
SELECT
    category,
    COUNT(*)                          AS total_txns,
    SUM(transaction_amount)           AS total_revenue,
    ROUND(AVG(transaction_amount), 2) AS avg_amount
FROM transactions
GROUP BY category
HAVING SUM(transaction_amount) > 50000
ORDER BY total_revenue DESC;


-- Q4: Top customers — more than 2 transactions
SELECT
    customer_name,
    COUNT(*)                AS txn_count,
    SUM(transaction_amount) AS total_spent
FROM transactions
GROUP BY customer_id, customer_name
HAVING COUNT(*) > 2
ORDER BY total_spent DESC;


-- Q5: Monthly revenue trend
SELECT
    TO_CHAR(transaction_date, 'YYYY-MM') AS month,
    COUNT(*)                             AS txn_count,
    SUM(transaction_amount)              AS monthly_revenue
FROM transactions
GROUP BY month
ORDER BY month;
-- Q6: Transactions with full customer details
SELECT
    t.transaction_id,
    c.customer_name,
    c.city,
    t.category,
    t.transaction_amount,
    t.status
FROM transactions t
INNER JOIN customers c ON t.customer_id = c.customer_id
ORDER BY t.transaction_amount DESC;


-- Q7: Revenue by city
SELECT
    c.city,
    COUNT(t.transaction_id)             AS total_txns,
    SUM(t.transaction_amount)           AS total_revenue,
    ROUND(AVG(t.transaction_amount), 2) AS avg_amount
FROM customers c
INNER JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.city
ORDER BY total_revenue DESC;


-- Q8: Customers with no transactions (LEFT JOIN)
SELECT c.customer_id, c.customer_name, c.city
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
WHERE t.transaction_id IS NULL;
-- Q9: CTE — customers above average spending
WITH avg_spend AS (
    SELECT AVG(transaction_amount) AS overall_avg FROM transactions
),
customer_totals AS (
    SELECT customer_name, SUM(transaction_amount) AS total_spent
    FROM transactions
    GROUP BY customer_id, customer_name
)
SELECT ct.customer_name, ct.total_spent, ROUND(a.overall_avg, 2) AS overall_avg
FROM customer_totals ct, avg_spend a
WHERE ct.total_spent > a.overall_avg
ORDER BY ct.total_spent DESC;
-- Q10: Running total + rank by amount
SELECT
    customer_name,
    transaction_date,
    transaction_amount,
    RANK() OVER (ORDER BY transaction_amount DESC)           AS amount_rank,
    SUM(transaction_amount) OVER (ORDER BY transaction_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS running_total
FROM transactions;


-- Q11: LAG — compare each transaction to customer's previous one
SELECT
    customer_name,
    transaction_date,
    transaction_amount,
    LAG(transaction_amount) OVER (
        PARTITION BY customer_id ORDER BY transaction_date
    )                                                        AS prev_amount,
    transaction_amount - LAG(transaction_amount) OVER (
        PARTITION BY customer_id ORDER BY transaction_date
    )                                                        AS change_in_amount
FROM transactions;
-- Q12: Full financial summary with segments and status label
SELECT
    customer_name,
    category,
    transaction_amount,
    CASE
        WHEN transaction_amount >= 100000 THEN 'High Value'
        WHEN transaction_amount >= 30000  THEN 'Mid Value'
        ELSE                                   'Low Value'
    END AS value_segment,
    CASE status
        WHEN 'Completed' THEN 'OK'
        WHEN 'Pending'   THEN 'Review'
        WHEN 'Failed'    THEN 'Alert'
    END AS status_flag
FROM transactions
ORDER BY transaction_amount DESC;