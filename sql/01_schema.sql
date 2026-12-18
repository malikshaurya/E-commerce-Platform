-- B103 Databases & Big Data — E-commerce database
-- Target: MySQL 8.0.16+ (also tested on MariaDB 10.4)
-- Run first: creates a clean database and all six tables.

CREATE DATABASE IF NOT EXISTS b103_ecommerce
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE b103_ecommerce;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items, payments, orders, products, customers, categories;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE categories (
  category_id  INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(50) NOT NULL UNIQUE,
  description  VARCHAR(255)
) ENGINE = InnoDB;

CREATE TABLE products (
  product_id    INT AUTO_INCREMENT PRIMARY KEY,
  category_id   INT NOT NULL,
  sku           VARCHAR(20) NOT NULL UNIQUE,
  name          VARCHAR(100) NOT NULL,
  unit_price    DECIMAL(10,2) NOT NULL,
  stock_qty     INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 5,
  CONSTRAINT chk_products_price CHECK (unit_price >= 0),
  CONSTRAINT chk_products_stock CHECK (stock_qty >= 0),
  CONSTRAINT chk_products_reorder CHECK (reorder_level >= 0),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id)
    REFERENCES categories (category_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_products_category (category_id)
) ENGINE = InnoDB;

CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name  VARCHAR(50) NOT NULL,
  last_name   VARCHAR(50) NOT NULL,
  email       VARCHAR(120) NOT NULL UNIQUE,
  phone       VARCHAR(20),
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

CREATE TABLE orders (
  order_id    BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status      ENUM('pending', 'paid', 'shipped', 'cancelled') NOT NULL DEFAULT 'pending',
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_orders_customer_date (customer_id, order_date),
  INDEX idx_orders_date (order_date)
) ENGINE = InnoDB;

-- unit_price is the agreed price at the time of sale, not a copy of current catalogue data.
CREATE TABLE order_items (
  order_id   BIGINT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
  CONSTRAINT chk_items_quantity CHECK (quantity > 0),
  CONSTRAINT chk_items_price CHECK (unit_price >= 0),
  CONSTRAINT fk_items_order FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_items_product FOREIGN KEY (product_id)
    REFERENCES products (product_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_items_product (product_id)
) ENGINE = InnoDB;

CREATE TABLE payments (
  payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id   BIGINT NOT NULL,
  paid_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  amount     DECIMAL(10,2) NOT NULL,
  method     ENUM('card', 'paypal', 'bank_transfer') NOT NULL,
  status     ENUM('completed', 'failed', 'refunded') NOT NULL DEFAULT 'completed',
  CONSTRAINT chk_payments_amount CHECK (amount > 0),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_payments_order_status (order_id, status)
) ENGINE = InnoDB;