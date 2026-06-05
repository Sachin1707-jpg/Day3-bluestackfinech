-- Query 1: Select all records from transactions table
SELECT *
FROM transactions;
-- Query 2: Select specific columns — customer name, amount, date
SELECT
    customer_id,
    customer_name,
    transaction_amount,
    transaction_date
FROM transactions;
-- Query 3: Select with column aliases for readability
SELECT
    customer_id        AS "Customer ID",
    customer_name      AS "Customer Name",
    transaction_amount AS "Amount (INR)",
    transaction_date   AS "Date"
FROM transactions;
-- Query 4: Transactions with amount greater than 50,000
SELECT
    customer_id,
    customer_name,
    transaction_amount,
    transaction_date
FROM transactions
WHERE transaction_amount > 50000;
-- Query 5: Transactions from a specific date range (last quarter)
SELECT
    customer_id,
    customer_name,
    transaction_amount,
    transaction_date
FROM transactions
WHERE transaction_date BETWEEN '2024-01-01' AND '2024-03-31';
-- Query 6: Filter by category AND minimum amount (compound WHERE)
SELECT
    customer_id,
    customer_name,
    category,
    transaction_amount
FROM transactions
WHERE category = 'Investment'
  AND transaction_amount >= 10000;
-- Query 7: Transactions where status is NOT completed (NULL-safe)
SELECT
    transaction_id,
    customer_name,
    transaction_amount,
    status
FROM transactions
WHERE status IS DISTINCT FROM 'Completed';
-- Query 8: Total transaction amount per category
SELECT
    category,
    COUNT(*)                          AS total_transactions,
    SUM(transaction_amount)           AS total_amount,
    ROUND(AVG(transaction_amount), 2) AS avg_amount
FROM transactions
GROUP BY category
ORDER BY total_amount DESC;
-- Query 9: Monthly revenue summary (group by year + month)
SELECT
    EXTRACT(YEAR  FROM transaction_date) AS txn_year,
    EXTRACT(MONTH FROM transaction_date) AS txn_month,
    COUNT(*)                             AS num_transactions,
    SUM(transaction_amount)              AS monthly_revenue
FROM transactions
GROUP BY txn_year, txn_month
ORDER BY txn_year, txn_month;
-- Query 10: Customer-wise total spending
SELECT
    customer_id,
    customer_name,
    COUNT(*)            AS num_transactions,
    SUM(transaction_amount) AS total_spent
FROM transactions
GROUP BY customer_id, customer_name
ORDER BY total_spent DESC;
-- Query 11: Categories where total transaction amount exceeds 1,00,000
SELECT
    category,
    SUM(transaction_amount) AS total_amount
FROM transactions
GROUP BY category
HAVING SUM(transaction_amount) > 100000
ORDER BY total_amount DESC;
-- Query 12: Customers who made more than 5 transactions
SELECT
    customer_id,
    customer_name,
    COUNT(*) AS num_transactions
FROM transactions
GROUP BY customer_id, customer_name
HAVING COUNT(*) > 5
ORDER BY num_transactions DESC;
-- Query 13: Months where average transaction value exceeded 25,000
SELECT
    EXTRACT(YEAR  FROM transaction_date) AS txn_year,
    EXTRACT(MONTH FROM transaction_date) AS txn_month,
    ROUND(AVG(transaction_amount), 2)    AS avg_amount
FROM transactions
GROUP BY txn_year, txn_month
HAVING AVG(transaction_amount) > 25000
ORDER BY txn_year, txn_month;
SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    t.category,
    c.customer_name,
    c.email,
    c.city
FROM transactions  t
INNER JOIN customers c ON t.customer_id = c.customer_id;
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    t.transaction_id,
    t.transaction_amount
FROM customers     c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
ORDER BY c.customer_id;
SELECT
    c.customer_id,
    c.customer_name,
    c.email
FROM customers     c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
WHERE t.transaction_id IS NULL;
SELECT
    c.city,
    COUNT(t.transaction_id)     AS total_transactions,
    SUM(t.transaction_amount)   AS total_revenue,
    ROUND(AVG(t.transaction_amount), 2) AS avg_transaction
FROM customers     c
INNER JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.city
ORDER BY total_revenue DESC;
SELECT
    t.transaction_id,
    c.customer_name,
    c.city,
    cat.category_name,
    cat.category_type,
    t.transaction_amount,
    t.transaction_date
FROM transactions   t
INNER JOIN customers   c   ON t.customer_id   = c.customer_id
INNER JOIN categories  cat ON t.category_id   = cat.category_id
ORDER BY t.transaction_date DESC;