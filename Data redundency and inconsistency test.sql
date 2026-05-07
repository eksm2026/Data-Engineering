-- Data Redundency and Inconsistency (for Banking)

-- Bad Design banking database
create database bad_bankingdb;
use bad_bankingdb;

DROP TABLE IF EXISTS account_file;
DROP TABLE IF EXISTS loan_file;
DROP TABLE IF EXISTS credit_card_file;

create table account_file(
	 account_id int primary key auto_increment,
     customer_id VARCHAR(20) NOT NULL,
     customer_name VARCHAR(100) NOT NULL, 
     address VARCHAR(255) NOT NULL, 
     phone VARCHAR(30), 
     account_type VARCHAR(50), 
     balance DECIMAL(12,2)
);

create table loan_file(
	loan_id int primary key auto_increment,
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100) NOT NULL, 
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(30),
    loan_type VARCHAR(50),
    loan_amount DECIMAL(12,2),
    oustanding_amount DECIMAL(12,2)
    );

CREATE TABLE credit_card_file(
	card_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100) NOT NULL, 
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(30),
    card_number VARCHAR(30),
    card_type VARCHAR(50),
    credit_limit DECIMAL(12,2)
);

-- Sample data with duplicated customer data

INSERT INTO account_file (customer_id,customer_name,address,phone,account_type,balance)
VALUES 
('C001', 'Aung Aung', 'No.10, Pyay Road, Yangon', '09-111111111', 'Savings', 500000.00),
('C002', 'Kyaw Kyaw', 'Np.22, Hledan Street, Yangon', '09-222222222', 'Current', 1200000.00), 
('C003', 'Kyaw Kyaw', 'No.45, Mandalay Road, Mandalay', '09-333333333', 'Savings', 300000.00);

ALTER TABLE loan_file CHANGE COLUMN oustanding_amount outstanding_amount DECIMAL(12,2);

INSERT INTO loan_file (customer_id,customer_name,address,phone, loan_type, loan_amount, outstanding_amount)
VALUES
('C001', 'Aung Aung', 'No.10, Pyay Road, Yangon', '09-111111111', 'Home Loan', 10000000.00, 7500000.00), 
('C002', 'Su Su', 'No.22, Hledan Street, Yangon', '09-222222222', 'Car Loan', 5000000.00, 2000000.00); 

INSERT INTO credit_card_file 
(customer_id, customer_name, address, phone, card_number, card_type, credit_limit) 
VALUES 
('C001', 'Aung Aung', 'No.10, Pyay Road, Yangon', '09-111111111', '4111111111111111', 'Gold', 2000000.00), 
('C003', 'Kyaw Kyaw', 'No.45, Mandalay Road, Mandalay', '09-333333333', '4222222222222222', 'Classic', 1000000.00);

SELECT * FROM account_file;
USE bad_bankingdb; 
SET SQL_SAFE_UPDATES = 0; 

UPDATE account_file
SET address = 'No.99, Inya Road, Yangon'
WHERE customer_id = 'C001';

-- workflow problem occocur when customer 'C001" was updated only in account_file
-- then check inconsistency

SELECT 'ACCOUNT FILE' AS source, customer_id, customer_name, address 
FROM account_file 
WHERE customer_id = 'C001' 
UNION ALL
SELECT 'LOAN FILE' AS source, customer_id, customer_name, address 
FROM loan_file 
WHERE customer_id = 'C001' 
UNION ALL 
SELECT 'CREDIT CARD FILE' AS source, customer_id, customer_name, address 
FROM credit_card_file 
WHERE customer_id = 'C001'; 

-- good design banking database 

CREATE DATABASE good_bankingdb;
USE good_bankingdb;

DROP TABLE IF EXISTS credit_cards; 
DROP TABLE IF EXISTS loans; 
DROP TABLE IF EXISTS accounts; 
DROP TABLE IF EXISTS customers;

CREATE TABLE customers ( 
customer_id VARCHAR(20) PRIMARY KEY, 
customer_name VARCHAR(100) NOT NULL, 
address VARCHAR(255) NOT NULL, 
phone VARCHAR(30), 
email VARCHAR(100), 
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
);

CREATE TABLE accounts(
	account_id INT PRIMARY KEY AUTO_INCREMENT, 
	customer_id VARCHAR(20) NOT NULL,
    balance DECIMAL(12,0) NOT NULL DEFAULT 0,
    opened_date DATE,
    CONSTRAINT fk_accounts_customer
		FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
-- use CASCADE for data consistency, avoid broken references, save manual update in multiple tables
-- use RESTRICT for blocks deletion on parent table while child row exists

CREATE TABLE loans(
	loan_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(20) NOT NULL,
    loan_type VARCHAR(50) NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL,
    outstanding_amount DECIMAL(12,2) NOT NULL,
    start_date DATE,
    CONSTRAINT fk_loans_customer
		FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE credit_cards ( 
    card_id INT PRIMARY KEY AUTO_INCREMENT, 
    customer_id VARCHAR(20) NOT NULL, 
    card_number VARCHAR(30) NOT NULL UNIQUE, 
    card_type VARCHAR(50), 
    credit_limit DECIMAL(12,2), 
    expiry_date DATE, 
    CONSTRAINT fk_cards_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT 
);

-- SAMPLE data with normalized design

INSERT INTO customers 
(customer_id, customer_name, address, phone, email) 
VALUES 
('C001', 'Aung Aung', 'No.10, Pyay Road, Yangon', '09-111111111', 'aung@example.com'), 
('C002', 'Su Su', 'No.22, Hledan Street, Yangon', '09-222222222', 'susu@example.com'), 
('C003', 'Kyaw Kyaw', 'No.45, Mandalay Road, Mandalay', '09-333333333', 'kyaw@example.com');

ALTER TABLE accounts
ADD COLUMN account_type VARCHAR(50) NOT NULL
AFTER customer_id;

DESCRIBE accounts;

INSERT INTO accounts 
(customer_id, account_type, balance, opened_date) 
VALUES 
('C001', 'Savings', 500000.00, '2024-01-10'), 
('C002', 'Current', 1200000.00, '2024-02-15'), 
('C003', 'Savings', 300000.00, '2024-03-01');
 
INSERT INTO loans 
(customer_id, loan_type, loan_amount, outstanding_amount, start_date) 
VALUES 
('C001', 'Home Loan', 10000000.00, 7500000.00, '2024-04-01'), 
('C002', 'Car Loan', 5000000.00, 2000000.00, '2024-05-10');
 
INSERT INTO credit_cards 
(customer_id, card_number, card_type, credit_limit, expiry_date) 
VALUES 
('C001', '4111111111111111', 'Gold', 2000000.00, '2028-12-31'), 
('C003', '4222222222222222', 'Classic', 1000000.00, '2027-11-30');

-- update customer address in one place only (Parent table)

UPDATE customers
SET address="NO.99, Inya Road, Yangon"
WHERE customer_id='C001';

-- check consistent result through join

SELECT c.customer_id, c.customer_name, c.address,
		a.account_type, a.balance,
        l.loan_type, l.outstanding_amount,
        cc.card_number, cc.card_type
FROM customers c
LEFT JOIN accounts a ON c.customer_id=a.customer_id
LEFT JOIN loans l ON c.customer_id=l.customer_id
LEFT JOIN credit_cards cc ON c.customer_id= cc.customer_id
WHERE c.customer_id='C001';

-- Test Cases 
-- Reset old data for C001

USE bad_bankingdb;

UPDATE account_file 
SET address = 'No.10, Pyay Road, Yangon' 
WHERE customer_id = 'C001'; 

UPDATE loan_file 
SET address = 'No.10, Pyay Road, Yangon' 
WHERE customer_id = 'C001'; 

UPDATE credit_card_file 
SET address = 'No.10, Pyay Road, Yangon' 
WHERE customer_id = 'C001';

 -- Update only account file 
UPDATE account_file 
SET address = 'No.99, Inya Road, Yangon' 
WHERE customer_id = 'C001';

-- GOOD RETAIL Database solution design

CREATE DATABASE good_retaildb;
USE good_retaildb;

DROP TABLE IF EXISTS sales; 
DROP TABLE IF EXISTS stores; 
DROP TABLE IF EXISTS products;


