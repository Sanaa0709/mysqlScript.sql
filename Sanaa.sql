-- ========================================================
-- 1. Database үүсгэх
-- ========================================================
CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;

-- ========================================================
-- 2. Хүснэгтүүд үүсгэх
-- ========================================================

-- Clients хүснэгт
CREATE TABLE IF NOT EXISTS clients (
    client_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE
);

-- Accounts хүснэгт
CREATE TABLE IF NOT EXISTS accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    client_id INT NOT NULL,
    balance DECIMAL(12,2) NOT NULL,
    account_type VARCHAR(50),
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);

-- Transactions хүснэгт
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Loans хүснэгт
CREATE TABLE IF NOT EXISTS loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    client_id INT NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL,
    interest_rate DECIMAL(5,2),
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);

-- ========================================================
-- 3. Sample Data оруулах
-- ========================================================

-- Clients өгөгдөл
INSERT INTO clients (name, email, phone) VALUES
('Bat', 'bat@mail.com', '99112233'),
('Bold', 'bold@mail.com', '99113344'),
('Saraa', 'saraa@mail.com', '99114455');

-- Accounts өгөгдөл
INSERT INTO accounts (client_id, balance, account_type) VALUES
(1, 500000.00, 'Saving'),
(1, 200000.00, 'Checking'),
(2, 1000000.00, 'Saving'),
(3, 300000.00, 'Checking');

-- Transactions өгөгдөл
INSERT INTO transactions (account_id, amount) VALUES
(1, 50000),
(1, 20000),
(2, 10000),
(3, 300000),
(3, 150000),
(3, 50000);

-- Loans өгөгдөл
INSERT INTO loans (client_id, loan_amount, interest_rate) VALUES
(1, 1000000, 5.5),
(2, 2000000, 6.0);

-- ========================================================
-- 4. SQL Query (JOIN, aggregation)
-- ========================================================

-- 4.1 Client + Account + Transaction (JOIN)
SELECT 
    c.name, 
    a.account_id, 
    t.amount, 
    t.transaction_date
FROM clients c
JOIN accounts a ON c.client_id = a.client_id
JOIN transactions t ON a.account_id = t.account_id;

-- 4.2 Account бүрийн гүйлгээний тоо
SELECT 
    account_id, 
    COUNT(*) AS transaction_count
FROM transactions
GROUP BY account_id;

-- 4.3 Хамгийн идэвхтэй account (хамгийн олон transaction)
SELECT 
    account_id, 
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY account_id
ORDER BY total_transactions DESC
LIMIT 1;

-- 4.4 2+ гүйлгээ хийсэн clients
SELECT 
    c.name, 
    COUNT(t.transaction_id) AS total_transactions
FROM clients c
JOIN accounts a ON c.client_id = a.client_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.client_id
HAVING COUNT(t.transaction_id) >= 2;

-- ========================================================
-- 5. Хэрэглэгч ба эрх (Security)
-- ========================================================

-- Users 
CREATE USER IF NOT EXISTS 'admin_user'@'localhost' IDENTIFIED BY 'admin123';
CREATE USER IF NOT EXISTS 'report_user'@'localhost' IDENTIFIED BY 'report123';

-- Эрх олгох
GRANT ALL PRIVILEGES ON bank_db.* TO 'admin_user'@'localhost';
GRANT SELECT ON bank_db.* TO 'report_user'@'localhost';

-- Эрх шалгах
SHOW GRANTS FOR 'admin_user'@'localhost';
SHOW GRANTS FOR 'report_user'@'localhost';