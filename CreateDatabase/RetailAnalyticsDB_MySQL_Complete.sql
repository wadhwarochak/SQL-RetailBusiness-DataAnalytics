/*
  RETAIL SALES & CUSTOMER ANALYTICS DATABASE
  MySQL 5.7+ compatible (no CTEs, no recursive queries, no window functions).

  WARNING: This script DROPS and recreates RetailAnalyticsDB.
  Any existing data in that database will be permanently deleted.

  Run the whole script in MySQL Workbench.
*/

DROP DATABASE IF EXISTS RetailAnalyticsDB;
CREATE DATABASE RetailAnalyticsDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE RetailAnalyticsDB;

-- =========================================================
-- 1. CREATE TABLES
-- =========================================================

CREATE TABLE Customers (
    customer_id       INT NOT NULL,
    first_name        VARCHAR(50) NOT NULL,
    last_name         VARCHAR(50) NOT NULL,
    email             VARCHAR(120) NOT NULL,
    gender            VARCHAR(30),
    city              VARCHAR(60) NOT NULL,
    state             VARCHAR(60) NOT NULL,
    registration_date DATE NOT NULL,
    PRIMARY KEY (customer_id),
    UNIQUE KEY uq_customers_email (email),
    KEY idx_customers_city (city)
) ENGINE=InnoDB;

CREATE TABLE Stores (
    store_id   INT NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city       VARCHAR(60) NOT NULL,
    state      VARCHAR(60) NOT NULL,
    region     VARCHAR(30) NOT NULL,
    PRIMARY KEY (store_id)
) ENGINE=InnoDB;

CREATE TABLE Products (
    product_id   INT NOT NULL,
    product_name VARCHAR(120) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    brand        VARCHAR(60) NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL,
    unit_cost    DECIMAL(10,2) NOT NULL,
    active       TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (product_id),
    KEY idx_products_category (category)
) ENGINE=InnoDB;

CREATE TABLE Orders (
    order_id      INT NOT NULL,
    customer_id   INT NOT NULL,
    store_id      INT NOT NULL,
    order_date    DATETIME NOT NULL,
    order_status  VARCHAR(20) NOT NULL,
    sales_channel VARCHAR(20) NOT NULL,
    PRIMARY KEY (order_id),
    KEY idx_orders_customer (customer_id),
    KEY idx_orders_store (store_id),
    KEY idx_orders_date (order_date),
    KEY idx_orders_status (order_status),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    CONSTRAINT fk_orders_store
        FOREIGN KEY (store_id) REFERENCES Stores(store_id)
) ENGINE=InnoDB;

CREATE TABLE OrderDetails (
    order_detail_id INT NOT NULL,
    order_id        INT NOT NULL,
    product_id      INT NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,
    discount_pct    DECIMAL(5,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (order_detail_id),
    KEY idx_orderdetails_order (order_id),
    KEY idx_orderdetails_product (product_id),
    CONSTRAINT fk_orderdetails_order
        FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT fk_orderdetails_product
        FOREIGN KEY (product_id) REFERENCES Products(product_id)
) ENGINE=InnoDB;

CREATE TABLE Payments (
    payment_id     INT NOT NULL,
    order_id       INT NOT NULL,
    payment_date   DATETIME NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    amount         DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (payment_id),
    KEY idx_payments_order (order_id),
    KEY idx_payments_status (payment_status),
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES Orders(order_id)
) ENGINE=InnoDB;

-- =========================================================
-- 2. CREATE A TEMPORARY NUMBERS TABLE (1 TO 5,000)
--    Uses digit cross joins instead of recursive CTEs.
-- =========================================================

DROP TEMPORARY TABLE IF EXISTS Numbers;

CREATE TEMPORARY TABLE Numbers (
    n INT NOT NULL PRIMARY KEY
) ENGINE=MEMORY;

INSERT INTO Numbers (n)
SELECT
    1
    + ones.d
    + tens.d * 10
    + hundreds.d * 100
    + thousands.d * 1000
FROM
    (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
     UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
CROSS JOIN
    (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
     UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
CROSS JOIN
    (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
     UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
CROSS JOIN
    (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
     UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS thousands
WHERE
    (1 + ones.d + tens.d * 10 + hundreds.d * 100 + thousands.d * 1000) <= 5000;

-- =========================================================
-- 3. INSERT 10 STORES
-- =========================================================

INSERT INTO Stores (store_id, store_name, city, state, region) VALUES
(1, 'Northstar Chandigarh', 'Chandigarh', 'Chandigarh', 'North'),
(2, 'Northstar Ludhiana', 'Ludhiana', 'Punjab', 'North'),
(3, 'Northstar Jaipur', 'Jaipur', 'Rajasthan', 'North'),
(4, 'Northstar Delhi', 'New Delhi', 'Delhi', 'North'),
(5, 'Northstar Mumbai', 'Mumbai', 'Maharashtra', 'West'),
(6, 'Northstar Pune', 'Pune', 'Maharashtra', 'West'),
(7, 'Northstar Bengaluru', 'Bengaluru', 'Karnataka', 'South'),
(8, 'Northstar Chennai', 'Chennai', 'Tamil Nadu', 'South'),
(9, 'Northstar Hyderabad', 'Hyderabad', 'Telangana', 'South'),
(10, 'Northstar Kolkata', 'Kolkata', 'West Bengal', 'East');

-- =========================================================
-- 4. INSERT 1,000 CUSTOMERS
-- =========================================================

INSERT INTO Customers
(customer_id, first_name, last_name, email, gender, city, state, registration_date)
SELECT
    n,
    ELT(MOD(n - 1, 20) + 1,
        'Aarav','Vivaan','Aditya','Vihaan','Arjun','Reyansh','Aanya','Diya','Anaya','Ira',
        'Riya','Saanvi','Meera','Ishita','Kabir','Rohan','Neha','Simran','Karan','Priya'),
    ELT(MOD(n * 7, 20) + 1,
        'Sharma','Verma','Singh','Kaur','Gupta','Patel','Mehta','Kumar','Malhotra','Kapoor',
        'Joshi','Reddy','Nair','Das','Bansal','Chopra','Gill','Mishra','Shah','Rao'),
    CONCAT('customer', n, '@example.com'),
    ELT(MOD(n, 3) + 1, 'Female','Male','Prefer not to say'),
    ELT(MOD(n * 3, 12) + 1,
        'Chandigarh','Patiala','Ambala','Mohali','Ludhiana','Delhi',
        'Jaipur','Mumbai','Pune','Bengaluru','Chennai','Hyderabad'),
    ELT(MOD(n * 3, 12) + 1,
        'Chandigarh','Punjab','Haryana','Punjab','Punjab','Delhi',
        'Rajasthan','Maharashtra','Maharashtra','Karnataka','Tamil Nadu','Telangana'),
    DATE_ADD('2021-01-01', INTERVAL MOD(n * 19, 1825) DAY)
FROM Numbers
WHERE n <= 1000;

-- =========================================================
-- 5. INSERT 100 PRODUCTS
-- =========================================================

INSERT INTO Products
(product_id, product_name, category, brand, unit_price, unit_cost, active)
SELECT
    n,
    CONCAT(
        ELT(MOD(n - 1, 10) + 1,
            'Everyday Backpack','Wireless Headphones','Cotton T-Shirt','Running Shoes',
            'Coffee Maker','Desk Lamp','Water Bottle','Smart Watch','Travel Mug','Yoga Mat'),
        ' - Model ', LPAD(n, 3, '0')
    ),
    ELT(MOD(n - 1, 10) + 1,
        'Bags','Electronics','Clothing','Footwear','Appliances',
        'Home','Accessories','Electronics','Home','Sports'),
    ELT(MOD(n * 5, 8) + 1,
        'Northstar','UrbanEdge','Nova','Apex','Everyday Co','BluePeak','Vertex','Aster'),
    ROUND(250 + MOD(n * 173, 4750) + (MOD(n, 100) / 100), 2),
    ROUND((250 + MOD(n * 173, 4750)) * (0.48 + MOD(n, 25) / 100), 2),
    IF(MOD(n, 13) = 0, 0, 1)
FROM Numbers
WHERE n <= 100;

-- =========================================================
-- 6. INSERT 5,000 ORDERS (DATES SPAN 2023-2025)
-- =========================================================

INSERT INTO Orders
(order_id, customer_id, store_id, order_date, order_status, sales_channel)
SELECT
    n,
    MOD(n * 17, 1000) + 1,
    MOD(n * 7, 10) + 1,
    DATE_ADD(
        DATE_ADD('2023-01-01 09:00:00', INTERVAL MOD(n * 37, 1095) DAY),
        INTERVAL MOD(n * 53, 600) MINUTE
    ),
    CASE
        WHEN MOD(n, 17) = 0 THEN 'Cancelled'
        WHEN MOD(n, 11) = 0 THEN 'Returned'
        WHEN MOD(n, 7) = 0 THEN 'Processing'
        ELSE 'Completed'
    END,
    ELT(MOD(n, 3) + 1, 'Online','In-store','Mobile App')
FROM Numbers;

-- =========================================================
-- 7. INSERT 15,000 ORDER DETAILS (3 LINES PER ORDER)
--    UNION ALL avoids derived-table JOIN syntax issues.
-- =========================================================

INSERT INTO OrderDetails
(order_detail_id, order_id, product_id, quantity, unit_price, discount_pct)

SELECT
    (o.order_id - 1) * 3 + 1,
    o.order_id,
    p.product_id,
    MOD(o.order_id + 2, 5) + 1,
    p.unit_price,
    CASE
        WHEN MOD(o.order_id, 10) = 0 THEN 20.00
        WHEN MOD(o.order_id, 5) = 0 THEN 10.00
        WHEN MOD(o.order_id, 3) = 0 THEN 5.00
        ELSE 0.00
    END
FROM Orders AS o
INNER JOIN Products AS p
    ON p.product_id = MOD(o.order_id * 7 + 13, 100) + 1

UNION ALL

SELECT
    (o.order_id - 1) * 3 + 2,
    o.order_id,
    p.product_id,
    MOD(o.order_id + 4, 5) + 1,
    p.unit_price,
    CASE
        WHEN MOD(o.order_id, 10) = 0 THEN 20.00
        WHEN MOD(o.order_id, 5) = 0 THEN 10.00
        WHEN MOD(o.order_id, 3) = 0 THEN 5.00
        ELSE 0.00
    END
FROM Orders AS o
INNER JOIN Products AS p
    ON p.product_id = MOD(o.order_id * 7 + 26, 100) + 1

UNION ALL

SELECT
    (o.order_id - 1) * 3 + 3,
    o.order_id,
    p.product_id,
    MOD(o.order_id + 6, 5) + 1,
    p.unit_price,
    CASE
        WHEN MOD(o.order_id, 10) = 0 THEN 20.00
        WHEN MOD(o.order_id, 5) = 0 THEN 10.00
        WHEN MOD(o.order_id, 3) = 0 THEN 5.00
        ELSE 0.00
    END
FROM Orders AS o
INNER JOIN Products AS p
    ON p.product_id = MOD(o.order_id * 7 + 39, 100) + 1;

-- =========================================================
-- 8. INSERT 5,000 PAYMENTS (ONE PER ORDER)
-- =========================================================

INSERT INTO Payments
(payment_id, order_id, payment_date, payment_method, payment_status, amount)
SELECT
    o.order_id,
    o.order_id,
    DATE_ADD(o.order_date, INTERVAL MOD(o.order_id, 5) DAY),
    ELT(MOD(o.order_id, 5) + 1,
        'Credit Card','Debit Card','UPI','Net Banking','Cash'),
    CASE
        WHEN o.order_status = 'Cancelled' THEN 'Refunded'
        WHEN o.order_status = 'Processing' THEN 'Pending'
        WHEN MOD(o.order_id, 19) = 0 THEN 'Failed'
        ELSE 'Paid'
    END,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount_pct / 100)), 2)
FROM Orders AS o
INNER JOIN OrderDetails AS od
    ON od.order_id = o.order_id
GROUP BY o.order_id, o.order_date, o.order_status;

DROP TEMPORARY TABLE IF EXISTS Numbers;

-- =========================================================
-- 9. VALIDATE RECORD COUNTS
-- =========================================================

SELECT 'Customers' AS table_name, COUNT(*) AS row_count FROM Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Stores', COUNT(*) FROM Stores
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'OrderDetails', COUNT(*) FROM OrderDetails
UNION ALL
SELECT 'Payments', COUNT(*) FROM Payments;

-- Expected counts:
-- Customers   1000
-- Products     100
-- Stores        10
-- Orders      5000
-- OrderDetails 15000
-- Payments    5000

-- =========================================================
-- 10. SAMPLE ANALYTICS QUERY: MONTHLY COMPLETED-ORDER REVENUE
-- =========================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(
        SUM(od.quantity * od.unit_price * (1 - od.discount_pct / 100)),
        2
    ) AS revenue
FROM Orders AS o
INNER JOIN OrderDetails AS od
    ON od.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;
