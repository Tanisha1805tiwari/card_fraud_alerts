# 💳 Card Fraud Alerts

## 📌 Project Overview

Card Fraud Alerts is a database management system project developed using **MySQL**. The main purpose of this project is to detect suspicious debit and credit card transactions.

The system identifies possible fraud when the same card is used in two different cities within a time interval of 10 minutes.

When suspicious activity is detected, the system:
- Identifies the suspicious transactions.
- Blocks the card automatically.
- Generates a fraud alert.
- Stores the alert details in the database.

## 🎯 Project Objective

To develop a database system that detects potentially fraudulent card transactions using SQL queries, joins, stored procedures, and transaction management.

## 🛠️ Technologies Used

- **Database:** MySQL
- **Language:** SQL
- **Platform:** MySQL Workbench / MySQL Command Line

## 📂 Database Tables

The project consists of four main tables.

| Table Name | Description |
|---|---|
| Card | Stores cardholder and card information. |
| Merchant | Stores merchant names, cities, and categories. |
| CardTxn | Stores card transaction details. |
| Alert | Stores detected fraud alerts. |

## ⚙️ Project Features

1. **Card Management:** Stores cardholder details and card status.
2. **Merchant Management:** Maintains merchant information, including city and category.
3. **Transaction Recording:** Stores transaction IDs, card IDs, merchant IDs, amounts, and timestamps.
4. **Fraud Detection:** Uses a self join to identify transactions made using the same card in different cities within 10 minutes.
5. **Automatic Card Blocking:** Blocks the card when suspicious activity is detected through the stored procedure.
6. **Alert Generation:** Records suspicious transactions in the Alert table.

## 🔍 Fraud Detection Logic

The project uses a SQL SELF JOIN to compare two transactions.

The fraud detection conditions are:

- Both transactions must belong to the same card.
- The transactions must occur in different cities.
- The time difference must be less than or equal to 10 minutes.

The SQL function `TIMESTAMPDIFF()` calculates the time difference in seconds.

The value `600` represents 10 minutes.

## 🗃️ SQL Concepts Used

| DBMS Concept | Application |
|---|---|
| Primary Key | Uniquely identifies records. |
| Foreign Key | Establishes relationships between tables. |
| Self Join | Compares transactions made using the same card. |
| Inner Join | Connects transaction and merchant details. |
| Stored Procedure | Automates transaction processing and fraud detection. |
| Normalisation (3NF) | Separates card, merchant, transaction, and alert information. |
| Transactions | Uses START TRANSACTION, COMMIT, and ROLLBACK. |
| Constraints | Maintains data integrity. |

## ▶️ How to Run the Project

### Step 1: Create the database

```sql
CREATE DATABASE CardFraudDB;
USE CardFraudDB;
```

### Step 2: Create the four tables

Create the following tables:
- Card
- Merchant
- CardTxn
- Alert

### Step 3: Insert sample data

Insert cardholder information and merchant details into their respective tables.

### Step 4: Insert transactions

Add sample card transactions with transaction timestamps.

### Step 5: Execute the fraud detection query

Run the self-join query to identify cards used in different cities within 10 minutes.

### Step 6: Test suspicious transactions

Insert a transaction using the same card in another city within 10 minutes.

Example:

```sql
INSERT INTO CardTxn
(card_id, merchant_id, amount, txn_time)
VALUES
(101, 2, 5000, '2026-12-10 10:07:00');
```

### Step 7: Run the stored procedure

Execute the `ProcessTransaction` stored procedure to automatically insert transactions, detect suspicious activity, block cards, and generate alerts.

### Step 8: View the results

Use the following queries:

```sql
SELECT * FROM Card;
SELECT * FROM CardTxn;
SELECT * FROM Alert;
```

## 📊 Expected Output

When the same card is used in two different cities within 10 minutes:

- The system identifies the suspicious transaction.
- The card status changes from ACTIVE to BLOCKED.
- An alert is generated in the Alert table.
- The suspicious transaction details are stored for further review.

## 🚀 Future Enhancements

- Add an interactive fraud monitoring dashboard.
- Send email or SMS alerts to cardholders.
- Detect unusual transaction amounts.
- Add customer verification before blocking cards.
- Generate daily and monthly fraud reports.

## 👩‍💻 Conclusion

The Card Fraud Alerts project demonstrates how DBMS concepts can be applied to a real-world banking problem. By using MySQL joins, stored procedures, normalisation, and transaction management, the system can identify suspicious card activity and automatically generate fraud alerts.

This project provides a basic simulation of how database systems can help improve banking transaction security.

---

**Project Type:** DBMS Industry Micro Project  
**Domain:** Banking and Fintech  
**Difficulty Level:** Advanced  
**Technology:** MySQL
