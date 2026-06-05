# Day3-bluestackfinech
SQL Internship Capstone — Financial Data Analysis
PostgreSQL-based financial data analysis project covering core SQL concepts:
SELECT, WHERE, GROUP BY, HAVING, JOINs, CTEs, Window Functions, and CASE WHEN.

Table of Contents
Project Overview
Repository Structure
Database Schema
How to Run
Query Reference
Dataset Description
Tools Used
Project Overview
This project was completed as part of a data analytics internship. The goal was to perform 10+ SQL queries on a real-world financial dataset using PostgreSQL and pgAdmin, and demonstrate understanding of:

Core SQL clauses (SELECT, WHERE, GROUP BY, HAVING)
All major JOIN types (INNER, LEFT, multi-table)
Advanced SQL (CTEs, Window Functions, CASE WHEN)
Database setup: schema creation and CSV data import
Repository Structure
sql-internship-capstone/
├── README.md                  ← you are here
├── schema.sql                 ← CREATE TABLE statements + indexes
├── queries.sql                ← 10+ core SQL queries (this guide covers these)
├── advanced_queries.sql       ← CTEs, Window Functions, CASE WHEN
├── capstone_queries.sql       ← Final master query file
└── data/
    └── financial_data.csv     ← Source dataset (imported into PostgreSQL)
Database Schema
Three tables are used in this project:

transactions
Column	Type	Description
transaction_id	SERIAL PK	Unique transaction identifier
customer_id	INT FK	References customers.customer_id
category_id	INT FK	References categories.category_id
customer_name	VARCHAR(100)	Full name of the customer
transaction_amount	NUMERIC(12,2)	Amount in INR
transaction_date	DATE	Date of the transaction
category	VARCHAR(50)	Category label (e.g. Investment)
status	VARCHAR(20)	Completed / Pending / Failed
customers
Column	Type	Description
customer_id	SERIAL PK	Unique customer identifier
customer_name	VARCHAR(100)	Full name
email	VARCHAR(100)	Email address
city	VARCHAR(50)	Customer's city
joined_date	DATE	Account creation date
categories
Column	Type	Description
category_id	SERIAL PK	Unique category identifier
category_name	VARCHAR(50)	Name (e.g. Investment, Savings)
category_type	VARCHAR(30)	Type (e.g. Credit, Debit)
How to Run
Prerequisites
PostgreSQL 15+ installed
pgAdmin 4 installed
This repository cloned locally
Step 1 — Create the database
Open pgAdmin, right-click on Servers → PostgreSQL, then:

Databases → Create → Database
Name: financial_db
Or run in the pgAdmin Query Tool:

sql
CREATE DATABASE financial_db;
Step 2 — Create tables
Open schema.sql in pgAdmin Query Tool and click Run (F5):

File → Open → schema.sql → Run
Step 3 — Import CSV data
In pgAdmin, right-click the transactions table:

Import/Export Data →
  Format : CSV
  Header : Yes
  File   : data/financial_data.csv
→ OK
Repeat for customers and categories tables.

Step 4 — Run the queries
Open any .sql file in pgAdmin Query Tool:

File → Open → queries.sql
Select a query block and press F5 (or click Run) to execute it.

Query Reference
queries.sql — Core SQL (18 queries)
Section 1 — Basic SELECT
#	Query	What it does
Q1	SELECT * FROM transactions	Fetches every row and column from the transactions table
Q2	Select specific columns	Returns only customer ID, name, amount, and date — cleaner output
Q3	Column aliases	Same as Q2 but renames columns to human-readable labels using AS
Section 2 — WHERE (Filtering)
#	Query	What it does
Q4	Amount > 50,000	Filters only high-value transactions above ₹50,000
Q5	Date range filter	Returns transactions between 1 Jan 2024 and 31 Mar 2024 using BETWEEN
Q6	Category + amount	Finds Investment-category transactions of ₹10,000 or more using AND
Q7	Status not completed	Returns all transactions that are NOT in Completed status using IS DISTINCT FROM
Section 3 — GROUP BY (Aggregation)
#	Query	What it does
Q8	Group by category	Counts transactions and sums total amount per category
Q9	Group by month	Breaks down total revenue and transaction count by year and month
Q10	Group by customer	Ranks customers by total amount spent across all their transactions
Section 4 — HAVING (Filter on Aggregates)
#	Query	What it does
Q11	Categories > ₹1,00,000	Shows only categories where the total sum exceeds ₹1,00,000
Q12	Customers with 5+ transactions	Finds frequent customers who transacted more than 5 times
Q13	Months avg > ₹25,000	Shows only months where the average transaction value was above ₹25,000
Section 5 — JOINs
#	Query	What it does
Q14	INNER JOIN customers	Combines transactions with customer details — only matched rows
Q15	LEFT JOIN all customers	Returns all customers, with NULLs where no transaction exists
Q16	Find zero-transaction customers	Uses LEFT JOIN + WHERE NULL to find customers who never transacted
Q17	JOIN + GROUP BY city	Aggregates total revenue and transaction count per customer city
Q18	Three-table JOIN	Joins transactions, customers, and categories together in one query
Dataset Description
File: data/financial_data.csv

The dataset contains simulated financial transaction records for a fictional company. It includes customer purchases, investments, and savings entries across multiple Indian cities.

~500 rows of transaction data
Date range: January 2023 – March 2024
Amount range: ₹500 – ₹2,00,000
Categories: Investment, Savings, Insurance, Loan Repayment, Utility
Tools Used
Tool	Purpose
PostgreSQL 15	Relational database engine
pgAdmin 4	GUI for DB creation, import, query execution
VS Code	Writing and editing .sql files
GitHub	Version control and portfolio upload
Google Drive	Report and screenshot storage for submission
Internship Project — Data Analytics Track

