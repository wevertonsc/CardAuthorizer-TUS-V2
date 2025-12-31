-- ===================================
-- CARD AUTHORIZER - MySQL Initialization
-- ===================================
-- Database: card_authorizer
-- Author: Weverton de Souza Castanho
-- Institution: TUS - Technology University Shannon
-- Date: December 2025
-- ===================================

-- ===================================
-- CREATE DATABASE
-- ===================================
CREATE DATABASE IF NOT EXISTS card_authorizer
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE card_authorizer;

-- ===================================
-- DROP EXISTING TABLES (Clean Start)
-- ===================================
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS history;
DROP TABLE IF EXISTS card;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS client;
DROP TABLE IF EXISTS brand;
SET FOREIGN_KEY_CHECKS = 1;

-- ===================================
-- CREATE TABLES
-- ===================================

CREATE TABLE brand (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE client (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255),
    email VARCHAR(255),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE messages (
    id BIGINT NOT NULL AUTO_INCREMENT,
    message VARCHAR(255),
    description VARCHAR(500),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE card (
    id BIGINT NOT NULL AUTO_INCREMENT,
    number VARCHAR(16) NOT NULL,
    cvv VARCHAR(4),
    expiration VARCHAR(7),
    balance DECIMAL(10,2),
    limits DECIMAL(10,2),
    brand_id BIGINT,
    client_id BIGINT,
    PRIMARY KEY (id),
    UNIQUE KEY UK_card_number (number),
    CONSTRAINT FK_card_brand FOREIGN KEY (brand_id) REFERENCES brand(id),
    CONSTRAINT FK_card_client FOREIGN KEY (client_id) REFERENCES client(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE history (
    id BIGINT NOT NULL AUTO_INCREMENT,
    card_id BIGINT,
    type_operation VARCHAR(50),
    value_operation DECIMAL(10,2),
    balance DECIMAL(10,2),
    date_operation DATETIME,
    server_ip VARCHAR(50),
    messages_id BIGINT,
    PRIMARY KEY (id),
    CONSTRAINT FK_history_card FOREIGN KEY (card_id) REFERENCES card(id),
    CONSTRAINT FK_history_messages FOREIGN KEY (messages_id) REFERENCES messages(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===================================
-- INSERT BRANDS
-- ===================================
INSERT INTO brand (id, name) VALUES
(1, 'Visa'),
(2, 'Mastercard'),
(3, 'American Express'),
(4, 'Discover'),
(5, 'Diners Club');

-- ===================================
-- INSERT CLIENTS
-- ===================================
INSERT INTO client (id, name, email) VALUES
(1, 'John Doe', 'john.doe@example.com'),
(2, 'Jane Smith', 'jane.smith@example.com'),
(3, 'Robert Johnson', 'robert.johnson@example.com'),
(4, 'Maria Garcia', 'maria.garcia@example.com'),
(5, 'Michael Brown', 'michael.brown@example.com'),
(6, 'Test User', 'test.user@example.com');

-- ===================================
-- INSERT MESSAGES
-- ===================================
-- IMPORTANT: ID mapping aligned with OperationService.java
INSERT INTO messages (id, message, description) VALUES
(1, 'ERROR', 'Invalid card number, Card not found, or System error'),
(2, 'ERROR', 'Invalid cardholder name or email'),
(3, 'ERROR', 'Card expired'),
(4, 'ERROR', 'Invalid CVV'),
(5, 'ERROR', 'Insufficient balance'),
(6, 'SUCCESS', 'Transaction completed successfully'),
(7, 'ERROR', 'Invalid card number'),
(8, 'ERROR', 'System error');

-- ===================================
-- INSERT CARDS
-- ===================================
-- Valid Luhn algorithm card numbers for testing

-- Visa Cards (start with 4)
INSERT INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(1, '4532015112830366', '123', '12/2027', 5000.00, 10000.00, 1, 1),
(2, '4556737586899855', '456', '06/2026', 7500.00, 15000.00, 1, 2),
(3, '4916338506082832', '789', '09/2028', 1000.00, 5000.00, 1, 3),
(4, '4024007198964305', '321', '03/2025', 10000.00, 20000.00, 1, 6);

-- Mastercard Cards (start with 5)
INSERT INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(5, '5425233430109903', '654', '11/2027', 3000.00, 8000.00, 2, 2),
(6, '5105105105105100', '987', '08/2026', 2500.00, 7000.00, 2, 3),
(7, '5555555555554444', '111', '12/2028', 15000.00, 25000.00, 2, 4);

-- American Express Cards (start with 3)
INSERT INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(8, '378282246310005', '1234', '05/2027', 20000.00, 50000.00, 3, 4),
(9, '371449635398431', '5678', '07/2026', 8000.00, 15000.00, 3, 5);

-- Discover Cards (start with 6)
INSERT INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(10, '6011111111111117', '222', '10/2027', 4500.00, 10000.00, 4, 5),
(11, '6011000990139424', '333', '04/2026', 6000.00, 12000.00, 4, 1);

-- ===================================
-- INSERT TRANSACTION HISTORY
-- ===================================
-- Using MySQL date functions

INSERT INTO history (id, card_id, type_operation, value_operation, balance, date_operation, server_ip, messages_id) VALUES
-- Card 1 (Visa) transactions
(1, 1, 'DEBIT', 100.00, 4900.00, DATE_SUB(NOW(), INTERVAL 5 DAY), '192.168.1.100', 6),
(2, 1, 'CREDIT', 500.00, 5400.00, DATE_SUB(NOW(), INTERVAL 4 DAY), '192.168.1.101', 6),
(3, 1, 'DEBIT', 200.00, 5200.00, DATE_SUB(NOW(), INTERVAL 3 DAY), '192.168.1.100', 6),
(4, 1, 'DEBIT', 200.00, 5000.00, DATE_SUB(NOW(), INTERVAL 2 DAY), '192.168.1.102', 6),

-- Card 2 (Visa) transactions
(5, 2, 'DEBIT', 250.00, 7250.00, DATE_SUB(NOW(), INTERVAL 6 DAY), '192.168.1.100', 6),
(6, 2, 'CREDIT', 1000.00, 8250.00, DATE_SUB(NOW(), INTERVAL 5 DAY), '192.168.1.103', 6),
(7, 2, 'DEBIT', 750.00, 7500.00, DATE_SUB(NOW(), INTERVAL 3 DAY), '192.168.1.100', 6),

-- Card 5 (Mastercard) transactions
(8, 5, 'DEBIT', 150.00, 2850.00, DATE_SUB(NOW(), INTERVAL 4 DAY), '10.0.0.1', 6),
(9, 5, 'CREDIT', 300.00, 3150.00, DATE_SUB(NOW(), INTERVAL 2 DAY), '10.0.0.2', 6),
(10, 5, 'DEBIT', 150.00, 3000.00, DATE_SUB(NOW(), INTERVAL 1 DAY), '10.0.0.1', 6),

-- Card 8 (American Express) transactions
(11, 8, 'DEBIT', 500.00, 19500.00, DATE_SUB(NOW(), INTERVAL 7 DAY), '172.16.0.1', 6),
(12, 8, 'CREDIT', 1500.00, 21000.00, DATE_SUB(NOW(), INTERVAL 6 DAY), '172.16.0.2', 6),
(13, 8, 'DEBIT', 1000.00, 20000.00, DATE_SUB(NOW(), INTERVAL 4 DAY), '172.16.0.1', 6);

-- ===================================
-- VERIFY DATA
-- ===================================
SELECT '=== Data Loading Summary ===' as '';
SELECT 'Brands loaded:' as Info, COUNT(*) as Count FROM brand;
SELECT 'Clients loaded:' as Info, COUNT(*) as Count FROM client;
SELECT 'Messages loaded:' as Info, COUNT(*) as Count FROM messages;
SELECT 'Cards loaded:' as Info, COUNT(*) as Count FROM card;
SELECT 'History records loaded:' as Info, COUNT(*) as Count FROM history;

SELECT '=== Sample Cards ===' as '';
SELECT 
    c.number as CardNumber,
    c.cvv as CVV,
    c.expiration as Expiration,
    c.balance as Balance,
    b.name as Brand,
    cl.name as ClientName
FROM card c
JOIN brand b ON c.brand_id = b.id
JOIN client cl ON c.client_id = cl.id
ORDER BY c.id
LIMIT 5;

SELECT '=== Database Ready ===' as Status;
