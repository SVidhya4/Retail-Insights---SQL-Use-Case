-- 1. SETUP & SCHEMA
CREATE DATABASE IF NOT EXISTS FreshMartDB;
USE FreshMartDB;

CREATE TABLE categories (
    categoryId INT PRIMARY KEY AUTO_INCREMENT,
    categoryName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE products (
    productId INT PRIMARY KEY AUTO_INCREMENT,
    productName VARCHAR(100) NOT NULL,
    categoryId INT,
    unitPrice DECIMAL(10, 2) NOT NULL,
    stockCount INT DEFAULT 0,
    purchaseDate DATE NOT NULL,
    expiryDate DATE NOT NULL,
    FOREIGN KEY (categoryId) REFERENCES categories(categoryId)
);

CREATE TABLE salesTransactions (
    saleId INT PRIMARY KEY AUTO_INCREMENT,
    transactionId INT NOT NULL,
    productId INT,
    quantitySold INT NOT NULL,
    unitPrice DECIMAL(10, 2) NOT NULL,
    saleDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (productId) REFERENCES products(productId)
);

-- 2. POPULATING CATEGORIES TABLE
INSERT INTO categories (categoryName) VALUES 
('Grains & Rice'), ('Pulses & Dals'), ('Spices & Masalas'), 
('Dairy & Cheese'), ('Cooking Oils'), ('Beverages'), 
('Snacks'), ('Fruits & Vegetables'), ('Bakery'), ('Personal Care');

-- 3. POPULATING PRODUCTS TABLE
INSERT INTO products (productName, categoryId, unitPrice, stockCount, purchaseDate, expiryDate) VALUES
('Daawat Basmati Rice 5kg', 1, 750.00, 120, '2026-03-01', '2027-03-01'),
('Tata Salt 1kg', 3, 28.00, 200, '2026-01-01', '2028-01-01'),
('Amul Butter 500g', 4, 275.00, 55, '2026-04-01', '2026-04-15'),
('Aashirvaad Atta 10kg', 1, 450.00, 80, '2026-03-15', '2026-06-15'),
('Maggi Masala 12-Pack', 7, 168.00, 45, '2026-02-10', '2026-10-10'),
('Fortune Sunflower Oil 1L', 5, 145.00, 90, '2026-04-01', '2027-04-01'),
('Everest Turmeric Powder', 3, 35.00, 15, '2026-03-20', '2026-04-14'),
('Parle-G Gold 1kg', 7, 120.00, 110, '2026-04-05', '2026-12-05'),
('Red Label Tea 500g', 6, 310.00, 30, '2025-12-01', '2026-12-01'),
('Moong Dal 1kg', 2, 140.00, 60, '2026-01-10', '2026-07-10'),
('Alphonso Mangoes 1 doz', 8, 1200.00, 25, '2026-04-05', '2026-04-20'),
('Paneer 200g', 4, 90.00, 40, '2026-04-07', '2026-04-14'), 
('MDH Kitchen King Masala', 3, 85.00, 0, '2025-11-01', '2026-11-01'),
('Britannia Marie Gold', 9, 40.00, 150, '2026-03-01', '2026-09-01'),
('Dettol Handwash Refill', 10, 99.00, 20, '2026-01-01', '2028-01-01');

-- 4. POPULATING SALESTRANSACTIONS TABLE
INSERT INTO salesTransactions (transactionId, productId, quantitySold, unitPrice, saleDate) VALUES
(5001, 1, 2, 750.00, '2026-04-08 10:00:00'),
(5001, 4, 1, 450.00, '2026-04-08 10:05:00'),
(5002, 6, 3, 145.00, '2026-04-09 11:30:00'),
(5003, 8, 5, 120.00, '2026-04-09 12:00:00'),
(4001, 1, 10, 740.00, '2026-03-15 09:00:00'),
(4002, 2, 20, 28.00, '2026-03-20 15:45:00'),
(4003, 11, 5, 1100.00, '2026-03-25 18:20:00'),
(3001, 5, 1, 168.00, '2026-01-15 10:00:00');

-- 5. THE REPORTS
-- REPORT 1: EXPIRING SOON (Next 7 days, Stock > 50)
SELECT productName, stockCount, expiryDate 
FROM products 
WHERE expiryDate <= DATE_ADD(CURDATE(), INTERVAL 7 DAY) 
AND stockCount > 50;

-- REPORT 2: DEAD STOCK (Not sold in 60 days)
SELECT p.productName, p.stockCount
FROM products p
LEFT JOIN salesTransactions s 
ON p.productId = s.productId 
AND s.saleDate >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
WHERE s.saleId IS NULL;

-- REPORT 3: REVENUE BY CATEGORY (Last Month - March 2026)
SELECT c.categoryName, SUM(s.quantitySold * s.unitPrice) AS totalRevenue
FROM salesTransactions s
JOIN products p ON s.productId = p.productId
JOIN categories c ON p.categoryId = c.categoryId
WHERE s.saleDate BETWEEN '2026-03-01' AND '2026-03-31'
GROUP BY c.categoryName
ORDER BY totalRevenue DESC;