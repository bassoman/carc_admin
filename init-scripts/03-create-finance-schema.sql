-- Finance Schema for Amateur Radio Club
-- Links to membership schema for transaction tracking

USE finance;

-- Funds table to manage different fund categories
CREATE TABLE IF NOT EXISTS funds (
    fund_id INT AUTO_INCREMENT PRIMARY KEY,
    fund_name VARCHAR(100) NOT NULL,
    fund_description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_fund_name (fund_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default funds
INSERT INTO funds (fund_name, fund_description) VALUES
('General Fund', 'General operating expenses and activities'),
('Repeater Fund', 'Maintenance and upgrades for repeater equipment'),
('Digipeater Fund', 'Maintenance and upgrades for digipeater equipment'),
('EOC Fund', 'Emergency Operations Center equipment and supplies');

-- Transaction types table
CREATE TABLE IF NOT EXISTS transaction_types (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL,
    type_category ENUM('Dues', 'Donation', 'Expense', 'Other') NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_type_name (type_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default transaction types
INSERT INTO transaction_types (type_name, type_category, description) VALUES
('Regular Member Dues', 'Dues', 'Annual dues payment for regular membership'),
('Associate Member Dues', 'Dues', 'Annual dues payment for associate membership'),
('Donation', 'Donation', 'General donation to club funds'),
('Equipment Purchase', 'Expense', 'Purchase of equipment or supplies'),
('Utilities', 'Expense', 'Utility payments (electric, internet, etc.)'),
('Insurance', 'Expense', 'Insurance payments'),
('Maintenance', 'Expense', 'Equipment or facility maintenance'),
('Event Expense', 'Expense', 'Expenses related to club events'),
('Refund', 'Other', 'Refund of previous payment');

-- Transactions table - main ledger
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT,
    transaction_date DATE NOT NULL,
    type_id INT NOT NULL,
    fund_id INT,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method ENUM('Cash', 'Check', 'Credit Card', 'Debit Card', 'PayPal', 'Venmo', 'Zelle', 'Other') NOT NULL,
    check_number VARCHAR(20),
    reference_number VARCHAR(100),
    description TEXT,
    fiscal_year INT NOT NULL,
    reconciled BOOLEAN DEFAULT FALSE,
    reconciled_date DATE,
    created_by VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES membership.members(member_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (type_id) REFERENCES transaction_types(type_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (fund_id) REFERENCES funds(fund_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_transaction_date (transaction_date),
    INDEX idx_member_id (member_id),
    INDEX idx_type_id (type_id),
    INDEX idx_fund_id (fund_id),
    INDEX idx_fiscal_year (fiscal_year),
    INDEX idx_reconciled (reconciled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Budget table for planning
CREATE TABLE IF NOT EXISTS budget (
    budget_id INT AUTO_INCREMENT PRIMARY KEY,
    fiscal_year INT NOT NULL,
    fund_id INT NOT NULL,
    category VARCHAR(100) NOT NULL,
    budgeted_amount DECIMAL(10, 2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (fund_id) REFERENCES funds(fund_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY unique_budget_item (fiscal_year, fund_id, category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- View: Member payment history
CREATE OR REPLACE VIEW member_payment_history AS
SELECT 
    t.transaction_id,
    t.transaction_date,
    m.member_id,
    m.call_sign,
    CONCAT(m.first_name, ' ', m.last_name) as member_name,
    tt.type_name,
    tt.type_category,
    f.fund_name,
    t.amount,
    t.payment_method,
    t.check_number,
    t.description,
    t.fiscal_year,
    t.reconciled
FROM transactions t
LEFT JOIN membership.members m ON t.member_id = m.member_id
JOIN transaction_types tt ON t.type_id = tt.type_id
LEFT JOIN funds f ON t.fund_id = f.fund_id
ORDER BY t.transaction_date DESC;

-- View: Fund balances
CREATE OR REPLACE VIEW fund_balances AS
SELECT 
    f.fund_id,
    f.fund_name,
    COALESCE(SUM(CASE 
        WHEN tt.type_category IN ('Dues', 'Donation', 'Other') AND t.amount > 0 THEN t.amount
        WHEN tt.type_category = 'Expense' THEN -ABS(t.amount)
        ELSE 0
    END), 0) as current_balance,
    COUNT(t.transaction_id) as transaction_count,
    MAX(t.transaction_date) as last_transaction_date
FROM funds f
LEFT JOIN transactions t ON f.fund_id = t.fund_id
LEFT JOIN transaction_types tt ON t.type_id = tt.type_id
WHERE f.is_active = TRUE
GROUP BY f.fund_id, f.fund_name;

-- View: Dues status by member
CREATE OR REPLACE VIEW member_dues_status AS
SELECT 
    m.member_id,
    m.call_sign,
    CONCAT(m.first_name, ' ', m.last_name) as member_name,
    m.membership_status,
    m.renewal_date,
    MAX(t.transaction_date) as last_dues_payment,
    SUM(CASE WHEN t.fiscal_year = YEAR(CURDATE()) THEN t.amount ELSE 0 END) as current_year_dues_paid,
    CASE 
        WHEN MAX(t.transaction_date) >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR) THEN 'Current'
        WHEN MAX(t.transaction_date) IS NULL THEN 'Never Paid'
        ELSE 'Overdue'
    END as dues_status
FROM membership.members m
LEFT JOIN transactions t ON m.member_id = t.member_id
LEFT JOIN transaction_types tt ON t.type_id = tt.type_id
WHERE tt.type_category = 'Dues' OR tt.type_category IS NULL
GROUP BY m.member_id, m.call_sign, m.first_name, m.last_name, m.membership_status, m.renewal_date;

-- View: Annual financial summary
CREATE OR REPLACE VIEW annual_summary AS
SELECT 
    t.fiscal_year,
    tt.type_category,
    f.fund_name,
    SUM(t.amount) as total_amount,
    COUNT(t.transaction_id) as transaction_count
FROM transactions t
JOIN transaction_types tt ON t.type_id = tt.type_id
LEFT JOIN funds f ON t.fund_id = f.fund_id
GROUP BY t.fiscal_year, tt.type_category, f.fund_name
ORDER BY t.fiscal_year DESC, tt.type_category, f.fund_name;

-- View: Monthly revenue and expenses
CREATE OR REPLACE VIEW monthly_summary AS
SELECT 
    YEAR(t.transaction_date) as year,
    MONTH(t.transaction_date) as month,
    DATE_FORMAT(t.transaction_date, '%Y-%m') as year_month,
    SUM(CASE WHEN tt.type_category IN ('Dues', 'Donation') THEN t.amount ELSE 0 END) as revenue,
    SUM(CASE WHEN tt.type_category = 'Expense' THEN ABS(t.amount) ELSE 0 END) as expenses,
    SUM(CASE WHEN tt.type_category IN ('Dues', 'Donation') THEN t.amount ELSE -ABS(t.amount) END) as net
FROM transactions t
JOIN transaction_types tt ON t.type_id = tt.type_id
GROUP BY YEAR(t.transaction_date), MONTH(t.transaction_date)
ORDER BY year DESC, month DESC;

-- Sample transactions for testing (optional - comment out if not needed)
-- Regular member dues payment
INSERT INTO transactions (member_id, transaction_date, type_id, fund_id, amount, payment_method, fiscal_year, description)
VALUES (1, '2025-01-15', 1, 1, 25.00, 'Check', 2025, 'Annual dues for 2025');

-- Donation to repeater fund
INSERT INTO transactions (member_id, transaction_date, type_id, fund_id, amount, payment_method, fiscal_year, description)
VALUES (2, '2025-02-10', 3, 2, 100.00, 'Credit Card', 2025, 'Donation to repeater fund');

-- Equipment purchase expense
INSERT INTO transactions (member_id, transaction_date, type_id, fund_id, amount, payment_method, fiscal_year, description)
VALUES (NULL, '2025-03-05', 4, 2, -350.00, 'Credit Card', 2025, 'New antenna for repeater site');
