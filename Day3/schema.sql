DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS customers    CASCADE;
DROP TABLE IF EXISTS categories   CASCADE;
CREATE TABLE categories (
    category_id   SERIAL        PRIMARY KEY,           -- auto-increment PK
    category_name VARCHAR(50)   NOT NULL UNIQUE,       -- e.g. Investment, Savings
    category_type VARCHAR(30)   NOT NULL               -- Credit or Debit
        CHECK (category_type IN ('Credit', 'Debit')),
    description   TEXT,                                -- optional description
    created_at    TIMESTAMP     DEFAULT NOW()          -- record creation time
);

COMMENT ON TABLE  categories              IS 'Lookup table for transaction categories';
COMMENT ON COLUMN categories.category_id  IS 'Auto-incremented primary key';
COMMENT ON COLUMN categories.category_name IS 'Unique category label';
COMMENT ON COLUMN categories.category_type IS 'Credit = money in, Debit = money out';
CREATE TABLE customers (
    customer_id   SERIAL        PRIMARY KEY,           -- auto-increment PK
    customer_name VARCHAR(100)  NOT NULL,              -- full name
    email         VARCHAR(100)  NOT NULL UNIQUE,       -- must be unique
    phone         VARCHAR(15),                         -- optional phone number
    city          VARCHAR(50)   NOT NULL,              -- customer city
    state         VARCHAR(50),                         -- optional state
    joined_date   DATE          NOT NULL               -- account creation date
        DEFAULT CURRENT_DATE,
    is_active     BOOLEAN       DEFAULT TRUE,          -- soft delete flag
    created_at    TIMESTAMP     DEFAULT NOW()
);

COMMENT ON TABLE  customers              IS 'Customer master table';
COMMENT ON COLUMN customers.customer_id  IS 'Auto-incremented primary key';
COMMENT ON COLUMN customers.email        IS 'Unique email per customer';
COMMENT ON COLUMN customers.is_active    IS 'FALSE = soft-deleted customer';
CREATE TABLE transactions (
    transaction_id     SERIAL          PRIMARY KEY,    -- auto-increment PK
    customer_id        INT             NOT NULL,       -- FK → customers
    category_id        INT             NOT NULL,       -- FK → categories
    customer_name      VARCHAR(100),                   -- denormalised for quick reads
    transaction_amount NUMERIC(12, 2)  NOT NULL        -- amount in INR, 2 decimal places
        CHECK (transaction_amount > 0),                -- amount must be positive
    transaction_date   DATE            NOT NULL,       -- date of transaction
    status             VARCHAR(20)     NOT NULL        -- transaction status
        DEFAULT 'Completed'
        CHECK (status IN ('Completed', 'Pending', 'Failed')),
    category           VARCHAR(50),                    -- denormalised category label
    reference_no       VARCHAR(30)     UNIQUE,         -- optional bank reference number
    remarks            TEXT,                           -- optional free-text notes
    created_at         TIMESTAMP       DEFAULT NOW(),
    -- Foreign key constraints
    CONSTRAINT fk_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE RESTRICT                             -- prevent deleting customer with transactions
        ON UPDATE CASCADE,

    CONSTRAINT fk_category
        FOREIGN KEY (category_id)
        REFERENCES categories (category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
COMMENT ON TABLE  transactions                   IS 'Fact table storing all financial transactions';
COMMENT ON COLUMN transactions.transaction_id     IS 'Auto-incremented primary key';
COMMENT ON COLUMN transactions.transaction_amount IS 'Amount in INR, must be > 0';
COMMENT ON COLUMN transactions.status             IS 'Completed | Pending | Failed';
COMMENT ON COLUMN transactions.reference_no       IS 'Unique bank/payment reference number';
-- Speed up filtering by date (used heavily in WHERE / GROUP BY)
CREATE INDEX idx_transactions_date
    ON transactions (transaction_date);
-- Speed up filtering by status
CREATE INDEX idx_transactions_status
    ON transactions (status);
-- Speed up JOIN on customer_id
CREATE INDEX idx_transactions_customer
    ON transactions (customer_id);
-- Speed up JOIN on category_id
CREATE INDEX idx_transactions_category
    ON transactions (category_id);
-- Speed up customer lookup by city
CREATE INDEX idx_customers_city
    ON customers (city);
-- Speed up category lookup by name
CREATE INDEX idx_categories_name
    ON categories (category_name);
INSERT INTO categories (category_name, category_type, description) VALUES
    ('Investment',     'Debit',  'Mutual funds, stocks, SIPs and other investments'),
    ('Savings',        'Credit', 'Deposits into savings accounts'),
    ('Insurance',      'Debit',  'Life, health, and vehicle insurance premiums'),
    ('Loan Repayment', 'Debit',  'EMIs and loan repayment transactions'),
    ('Utility',        'Debit',  'Electricity, water, internet, and mobile bills'),
    ('Salary',         'Credit', 'Monthly salary credits'),
    ('Transfer',       'Debit',  'Fund transfers to other accounts'),
    ('Refund',         'Credit', 'Cashbacks and refunds received');
-- List all tables
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- Check column details for transactions table
SELECT
    column_name,
    data_type,
    character_maximum_length,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_name = 'transactions'
ORDER BY ordinal_position;
