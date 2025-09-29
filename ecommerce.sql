-- E-COMMERCE STORE DATABASE MANAGEMENT SYSTEM

-- This database manages an online store with customers, products, 
-- orders, payments, reviews, and shipping information.

-- Drop database if exists (for clean slate)
DROP DATABASE IF EXISTS ecommerce_store;

-- Create the database
CREATE DATABASE ecommerce_store;

-- Use the database
USE ecommerce_store;

-- TABLE 1: customers
-- Stores customer information

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    date_registered DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    CONSTRAINT chk_email CHECK (email LIKE '%@%.%')
);

-- TABLE 2: addresses
-- Stores customer shipping and billing addresses
-- Relationship: One-to-Many (One customer can have multiple addresses)

CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_type ENUM('Shipping', 'Billing', 'Both') NOT NULL,
    street_address VARCHAR(200) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state_province VARCHAR(100),
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) NOT NULL,
    is_default BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);

-- TABLE 3: categories
-- Stores product categories

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    parent_category_id INT,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

-- TABLE 4: products
-- Stores product information
-- Relationship: Many-to-One (Many products belong to one category)

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
    category_id INT,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    sku VARCHAR(50) NOT NULL UNIQUE,
    weight_kg DECIMAL(8, 2),
    dimensions VARCHAR(50),
    date_added DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_price CHECK (price >= 0),
    CONSTRAINT chk_stock CHECK (stock_quantity >= 0)
);


-- TABLE 5: product_images
-- Stores product images
-- Relationship: One-to-Many (One product can have multiple images)

CREATE TABLE product_images (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    display_order INT DEFAULT 0,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);


-- TABLE 6: orders
-- Stores customer orders
-- Relationship: Many-to-One (Many orders belong to one customer)

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled') 
        DEFAULT 'Pending',
    shipping_address_id INT NOT NULL,
    billing_address_id INT NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    tax_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    shipping_cost DECIMAL(10, 2) NOT NULL DEFAULT 0,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT chk_amounts CHECK (
        subtotal >= 0 AND 
        tax_amount >= 0 AND 
        shipping_cost >= 0 AND 
        total_amount >= 0
    )
);


-- TABLE 7: order_items
-- Stores individual items in each order
-- Relationship: Many-to-Many bridge table (Orders <-> Products)

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_item_price CHECK (unit_price >= 0 AND subtotal >= 0)
);


-- TABLE 8: payments
-- Stores payment information
-- Relationship: One-to-One (One order has one payment)

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_method ENUM('Credit Card', 'Debit Card', 'PayPal', 'Bank Transfer', 'Cash on Delivery') 
        NOT NULL,
    payment_status ENUM('Pending', 'Completed', 'Failed', 'Refunded') 
        DEFAULT 'Pending',
    payment_date DATETIME,
    transaction_id VARCHAR(100) UNIQUE,
    amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount >= 0)
);


-- TABLE 9: shipping
-- Stores shipping information
-- Relationship: One-to-One (One order has one shipping record)

CREATE TABLE shipping (
    shipping_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    carrier VARCHAR(100),
    tracking_number VARCHAR(100) UNIQUE,
    shipping_date DATETIME,
    estimated_delivery DATETIME,
    actual_delivery DATETIME,
    shipping_status ENUM('Preparing', 'In Transit', 'Out for Delivery', 'Delivered', 'Failed') 
        DEFAULT 'Preparing',
    FOREIGN KEY (order_id) REFERENCES orders(order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);


-- TABLE 10: reviews
-- Stores product reviews by customers
-- Relationship: Many-to-Many (Customers review Products)

CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    rating INT NOT NULL,
    review_title VARCHAR(200),
    review_text TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT unique_customer_product_review UNIQUE (product_id, customer_id)
);


-- TABLE 11: shopping_cart
-- Stores items in customer shopping carts
-- Relationship: Many-to-Many bridge table (Customers <-> Products)

CREATE TABLE shopping_cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    date_added DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_cart_quantity CHECK (quantity > 0),
    CONSTRAINT unique_cart_item UNIQUE (customer_id, product_id)
);


-- TABLE 12: wishlist
-- Stores products saved to customer wishlists
-- Relationship: Many-to-Many (Customers wishlist Products)

CREATE TABLE wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    date_added DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT unique_wishlist_item UNIQUE (customer_id, product_id)
);


-- INDEXES FOR PERFORMANCE OPTIMIZATION

-- Index on customer email for faster login queries
CREATE INDEX idx_customer_email ON customers(email);

-- Index on product SKU for faster inventory lookups
CREATE INDEX idx_product_sku ON products(sku);

-- Index on order status for filtering orders
CREATE INDEX idx_order_status ON orders(order_status);

-- Index on order date for date-range queries
CREATE INDEX idx_order_date ON orders(order_date);

-- Index on product category for category browsing
CREATE INDEX idx_product_category ON products(category_id);

-- Composite index for efficient order item lookups
CREATE INDEX idx_order_items_composite ON order_items(order_id, product_id);

-- Index on payment status for payment tracking
CREATE INDEX idx_payment_status ON payments(payment_status);

-- Index on shipping tracking number for shipment tracking
CREATE INDEX idx_tracking_number ON shipping(tracking_number);


-- DATABASE SCHEMA SUMMARY

-- RELATIONSHIPS IMPLEMENTED:

-- 1. ONE-TO-MANY:
--    - customers -> addresses (one customer, many addresses)
--    - customers -> orders (one customer, many orders)
--    - categories -> products (one category, many products)
--    - products -> product_images (one product, many images)
--    - orders -> order_items (one order, many items)

-- 2. ONE-TO-ONE:
--    - orders -> payments (one order, one payment)
--    - orders -> shipping (one order, one shipping record)

-- 3. MANY-TO-MANY:
--    - customers <-> products (via order_items)
--    - customers <-> products (via reviews)
--    - customers <-> products (via shopping_cart)
--    - customers <-> products (via wishlist)

-- 4. SELF-REFERENCING:
--    - categories -> categories (subcategories)

-- Display success message
SELECT 'E-commerce Store Database Created Successfully!' AS Status;
