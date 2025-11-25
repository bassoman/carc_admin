-- Membership Schema for Amateur Radio Club
-- Supports multiple operators per address

USE membership;

-- Addresses table to store unique physical locations
CREATE TABLE IF NOT EXISTS addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    street_address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) DEFAULT 'USA',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_address (street_address, city, state, postal_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Members table to store individual amateur radio operators
CREATE TABLE IF NOT EXISTS members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    address_id INT NOT NULL,
    call_sign VARCHAR(20) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(20),
    license_class ENUM('Technician', 'General', 'Amateur Extra', 'Novice') NOT NULL,
    membership_status ENUM('Active', 'Inactive', 'Honorary', 'Life') DEFAULT 'Active',
    join_date DATE NOT NULL,
    renewal_date DATE,
    birth_date DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (address_id) REFERENCES addresses(address_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    UNIQUE KEY unique_call_sign (call_sign),
    INDEX idx_last_name (last_name),
    INDEX idx_membership_status (membership_status),
    INDEX idx_address_id (address_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Emergency contacts table
CREATE TABLE IF NOT EXISTS emergency_contacts (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    contact_name VARCHAR(200) NOT NULL,
    relationship VARCHAR(50),
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- View to get members with their address information
CREATE OR REPLACE VIEW member_addresses AS
SELECT 
    m.member_id,
    m.call_sign,
    m.first_name,
    m.last_name,
    m.email,
    m.phone,
    m.license_class,
    m.membership_status,
    m.join_date,
    m.renewal_date,
    a.street_address,
    a.city,
    a.state,
    a.postal_code,
    a.country
FROM members m
JOIN addresses a ON m.address_id = a.address_id;

-- View to see households with multiple operators
CREATE OR REPLACE VIEW households AS
SELECT 
    a.address_id,
    a.street_address,
    a.city,
    a.state,
    a.postal_code,
    COUNT(m.member_id) as operator_count,
    GROUP_CONCAT(CONCAT(m.call_sign, ' (', m.first_name, ' ', m.last_name, ')') ORDER BY m.last_name SEPARATOR ', ') as operators
FROM addresses a
JOIN members m ON a.address_id = m.address_id
GROUP BY a.address_id, a.street_address, a.city, a.state, a.postal_code
HAVING operator_count > 1;

-- Insert some sample data for testing (optional - comment out if not needed)
-- Sample address
INSERT INTO addresses (street_address, city, state, postal_code) 
VALUES ('123 Radio Lane', 'Springfield', 'IL', '62701');

-- Sample members at the same address
INSERT INTO members (address_id, call_sign, first_name, last_name, email, phone, license_class, join_date) 
VALUES 
(1, 'W9ABC', 'John', 'Smith', 'john.smith@example.com', '555-0101', 'Amateur Extra', '2023-01-15'),
(1, 'KD9XYZ', 'Jane', 'Smith', 'jane.smith@example.com', '555-0102', 'General', '2023-03-20');
