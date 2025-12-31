--+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
--| TUS - Technology University Shannon - Athlone            |
--| Container Design and Deployment - (AL_KCNCM_9_1) 29433	 |
--+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
--| Candidate: Weverton de Souza Castanho		             |
--| Email: wevertonsc@gmail.com				                 |
--| Data: 31.DECEMBER.2025					                 |
--+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +

-- ===================================
-- CARD AUTHORIZER - MySQL Data
-- ===================================
-- Database: card_authorizer
-- Compatible with: MySQL 5.7+
-- ===================================

-- ===================================
-- INSERT BRANDS
-- ===================================
INSERT IGNORE INTO brand (id, name) VALUES
(1, 'Visa'),
(2, 'Mastercard'),
(3, 'American Express'),
(4, 'Discover'),
(5, 'Diners Club');

-- ===================================
-- INSERT CLIENTS
-- ===================================
INSERT IGNORE INTO client (id, name, email) VALUES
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
INSERT IGNORE INTO messages (id, message) VALUES
(1, 'ERROR'),
(2, 'ERROR'),
(3, 'ERROR'),
(4, 'ERROR'),
(5, 'ERROR'),
(6, 'SUCCESS'),
(7, 'Invalid card number'),
(8, 'System error');

-- ===================================
-- INSERT CARDS
-- ===================================
-- Valid Luhn algorithm card numbers for testing

-- Visa Cards (start with 4)
INSERT IGNORE INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(1, '4532015112830366', '123', '12/2027', 5000.00, 10000.00, 1, 1),
(2, '4556737586899855', '456', '06/2026', 7500.00, 15000.00, 1, 2),
(3, '4916338506082832', '789', '09/2028', 1000.00, 5000.00, 1, 3),
(4, '4024007198964305', '321', '03/2025', 10000.00, 20000.00, 1, 6);

-- Mastercard Cards (start with 5)
INSERT IGNORE INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(5, '5425233430109903', '654', '11/2027', 3000.00, 8000.00, 2, 2),
(6, '5105105105105100', '987', '08/2026', 2500.00, 7000.00, 2, 3),
(7, '5555555555554444', '111', '12/2028', 15000.00, 25000.00, 2, 4);

-- American Express Cards (start with 3)
INSERT IGNORE INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(8, '378282246310005', '1234', '05/2027', 20000.00, 50000.00, 3, 4),
(9, '371449635398431', '5678', '07/2026', 8000.00, 15000.00, 3, 5);

-- Discover Cards (start with 6)
INSERT IGNORE INTO card (id, number, cvv, expiration, balance, limits, brand_id, client_id) VALUES
(10, '6011111111111117', '222', '10/2027', 4500.00, 10000.00, 4, 5),
(11, '6011000990139424', '333', '04/2026', 6000.00, 12000.00, 4, 1);

-- ===================================
-- INSERT TRANSACTION HISTORY
-- ===================================
-- Using MySQL date functions

INSERT IGNORE INTO history (id, card_id, type_operation, value_operation, balance, date_operation, server_ip, messages_id) VALUES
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
