CREATE DATABASE customer_purchase_analysis;
USE customer_purchase_analysis;
SHOW DATABASES;
SELECT DATABASE();

CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100),
    gender VARCHAR(10),
    age INT,
    city VARCHAR(50),
    customer_segment VARCHAR(20),
    registration_date DATE
);
CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_status VARCHAR(20)
);
CREATE TABLE stores (
    store_id VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(100),
    city VARCHAR(50),
    store_type VARCHAR(20),
    opening_date DATE,
    store_status VARCHAR(20)
);
CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10),
    store_id VARCHAR(10),
    order_date DATE,
    order_status VARCHAR(20),
    payment_method VARCHAR(30),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (store_id)
    REFERENCES stores(store_id)
);
CREATE TABLE order_items (
    order_item_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(10),
    product_id VARCHAR(10),
    quantity INT,
    unit_price DECIMAL(10,2),
    line_total DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);
SHOW TABLES;
DESC customers;
DESC products;
DESC stores;
DESC orders;
DESC order_items;
SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'stores', COUNT(*)
FROM stores

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items;
SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
SELECT COUNT(*) AS unmatched_stores
FROM orders o
LEFT JOIN stores s
ON o.store_id = s.store_id
WHERE s.store_id IS NULL;
SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;
SELECT COUNT(*) AS unmatched_orders
FROM order_items oi
LEFT JOIN orders o
ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT COUNT(*) AS total_products
FROM products;
SELECT COUNT(*) AS total_stores
FROM stores;
SELECT COUNT(*) AS total_orders
FROM orders;
SELECT COUNT(*) AS total_order_items
FROM order_items;
SELECT DISTINCT customer_segment
FROM customers;
SELECT COUNT(DISTINCT city) AS total_cities
FROM customers;
SELECT DISTINCT category
FROM products;
SELECT 
    product_status,
    COUNT(*) AS total_products
FROM products
GROUP BY product_status;
SELECT
    store_status,
    COUNT(*) AS total_stores
FROM stores
GROUP BY store_status;
SELECT DISTINCT store_type
FROM stores;
SELECT DISTINCT order_status
FROM orders;
SELECT DISTINCT payment_method
FROM orders;
SELECT SUM(quantity) AS total_quantity_purchased
FROM order_items;
SELECT SUM(line_total) AS total_purchase_value
FROM order_items;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_orders DESC;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    SUM(oi.line_total) AS total_purchase_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_purchase_value DESC;
SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_segment
ORDER BY total_purchase_value DESC;
SELECT
    c.city,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.city
ORDER BY total_purchase_value DESC;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    SUM(oi.quantity) AS total_quantity_purchased
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_quantity_purchased DESC;
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value,
    ROUND(
        SUM(oi.line_total) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY average_order_value DESC;
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.line_total) AS order_value
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        o.order_id,
        o.customer_id
)

SELECT
    c.customer_segment,
    COUNT(ot.order_id) AS total_orders,
    ROUND(AVG(ot.order_value), 2) AS average_order_value
FROM customers c
JOIN order_totals ot
    ON c.customer_id = ot.customer_id
GROUP BY c.customer_segment
ORDER BY average_order_value DESC;
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.customer_segment
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_orders ASC;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    MAX(o.order_date) AS last_order_date
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY last_order_date ASC;
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_quantity_sold DESC;
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.line_total) AS total_purchase_value
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_purchase_value DESC;
SELECT
    p.category,
    SUM(oi.line_total) AS total_purchase_value
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY total_purchase_value DESC;
SELECT
    p.category,
    p.sub_category,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY
    p.category,
    p.sub_category
ORDER BY total_quantity_sold DESC;
SELECT
    p.product_id,
    p.product_name,
    p.category,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_quantity_sold ASC;
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.product_status,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
WHERE p.product_status = 'Discontinued'
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.product_status
ORDER BY total_purchase_value DESC;
SELECT
    p.category,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.line_total) AS total_purchase_value
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY total_purchase_value DESC;
SELECT
    s.store_id,
    s.store_name,
    s.city,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
GROUP BY
    s.store_id,
    s.store_name,
    s.city
ORDER BY total_orders DESC;
SELECT
    s.store_id,
    s.store_name,
    s.city,
    SUM(oi.line_total) AS total_purchase_value
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    s.store_id,
    s.store_name,
    s.city
ORDER BY total_purchase_value DESC;
SELECT
    s.store_type,
    COUNT(DISTINCT s.store_id) AS total_stores,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
    AND o.order_status = 'Completed'
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY s.store_type
ORDER BY total_purchase_value DESC;
SELECT
    s.city,
    COUNT(DISTINCT s.store_id) AS total_stores,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
    AND o.order_status = 'Completed'
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY s.city
ORDER BY total_purchase_value DESC;
SELECT
    s.store_id,
    s.store_name,
    s.city,
    COUNT(DISTINCT o.customer_id) AS total_customers
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
GROUP BY
    s.store_id,
    s.store_name,
    s.city
ORDER BY total_customers DESC;
SELECT
    s.store_status,
    COUNT(DISTINCT s.store_id) AS total_stores,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
    AND o.order_status = 'Completed'
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY s.store_status
ORDER BY total_purchase_value DESC;
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.payment_method
ORDER BY total_purchase_value DESC;
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;
SELECT
    s.store_name,
    s.city,
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
GROUP BY
    s.store_name,
    s.city,
    o.order_status
ORDER BY s.store_name, total_orders DESC;
SELECT
    c.customer_segment,
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_segment,
    o.order_status
ORDER BY c.customer_segment, total_orders DESC;
WITH order_totals AS (
    SELECT
        o.order_id,
        o.payment_method,
        o.order_status,
        SUM(oi.line_total) AS order_value
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY
        o.order_id,
        o.payment_method,
        o.order_status
)
SELECT
    payment_method,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_value), 2) AS average_order_value
FROM order_totals
GROUP BY payment_method
ORDER BY average_order_value DESC;
SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY total_purchase_value DESC;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_purchase_value DESC
LIMIT 10;
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'Completed' THEN o.order_id
    END) AS completed_orders,
    COALESCE(SUM(
        CASE
            WHEN o.order_status = 'Completed' THEN oi.line_total
            ELSE 0
        END
    ), 0) AS total_purchase_value
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY completed_orders ASC, total_purchase_value ASC;
SELECT
    p.product_id,
    p.product_name,
    p.category,
    COALESCE(SUM(
        CASE
            WHEN o.order_status = 'Completed' THEN oi.quantity
            ELSE 0
        END
    ), 0) AS total_quantity_sold
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
LEFT JOIN orders o
    ON oi.order_id = o.order_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_quantity_sold DESC;
SELECT
    p.category,
    SUM(oi.line_total) AS total_purchase_value,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY total_purchase_value DESC;
SELECT
    s.store_id,
    s.store_name,
    s.city,
    s.store_type,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    COALESCE(SUM(oi.line_total), 0) AS total_purchase_value
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
    AND o.order_status = 'Completed'
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    s.store_id,
    s.store_name,
    s.city,
    s.store_type
ORDER BY total_purchase_value DESC;
SELECT
    s.store_name,
    s.city,
    COUNT(DISTINCT o.order_id) AS cancelled_orders
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
WHERE o.order_status = 'Cancelled'
GROUP BY
    s.store_name,
    s.city
ORDER BY cancelled_orders DESC;
SELECT
    p.product_name,
    p.category,
    SUM(oi.quantity) AS cancelled_quantity,
    SUM(oi.line_total) AS cancelled_order_value
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY cancelled_order_value DESC;
SELECT
    payment_method,
    COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY payment_method
ORDER BY cancelled_orders DESC;
SELECT
    c.customer_segment,
    p.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.line_total) AS total_purchase_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'Completed'
GROUP BY
    c.customer_segment,
    p.category
ORDER BY total_purchase_value DESC;
SELECT
    s.store_name,
    s.city,
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.line_total) AS total_purchase_value
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    s.store_id,
    s.store_name,
    s.city,
    c.customer_segment
ORDER BY total_purchase_value DESC;
