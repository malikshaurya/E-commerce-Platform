-- B103 E-commerce database — CRUD and advanced business queries.
-- Run third, after 01_schema.sql and 02_seed_data.sql.
-- C04 is intentionally last: order 30 is evidence for Q07 before it is cancelled.

USE b103_ecommerce;

-- C01 | Register a customer | INSERT + LAST_INSERT_ID()
INSERT INTO customers (first_name, last_name, email, phone)
VALUES ('Test', 'Customer', 'test.customer@example.com', NULL);

SELECT customer_id, first_name, last_name, email
FROM customers
WHERE customer_id = LAST_INSERT_ID();

-- C02 | Place a two-item order and decrement stock | transaction + variables
-- shortcut: assumes the seeded stock is sufficient; for concurrent sales, move this
-- to a stored procedure that checks affected rows and SIGNALs on insufficient stock.
START TRANSACTION;

INSERT INTO orders (customer_id, order_date, status)
VALUES (1, '2026-11-30 12:00:00', 'pending');

SET @new_order_id = LAST_INSERT_ID();

SELECT unit_price INTO @price_product_1 FROM products WHERE product_id = 1;
SELECT unit_price INTO @price_product_2 FROM products WHERE product_id = 2;

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES
  (@new_order_id, 1, 1, @price_product_1),
  (@new_order_id, 2, 2, @price_product_2);

UPDATE products SET stock_qty = stock_qty - 1
WHERE product_id = 1 AND stock_qty >= 1;

UPDATE products SET stock_qty = stock_qty - 2
WHERE product_id = 2 AND stock_qty >= 2;

COMMIT;

SELECT @new_order_id AS new_order_id;

-- C03 | Change a price and restock | guarded UPDATE
UPDATE products
SET unit_price = 19.99,
    stock_qty = stock_qty + 10
WHERE product_id = 3;

SELECT product_id, sku, unit_price, stock_qty
FROM products
WHERE product_id = 3;

-- R01 | Retrieve one order by primary key | single-table SELECT
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE order_id = 1;

-- Q01 | Full invoice for order 1 | four-table JOIN + calculated line total
SELECT
  o.order_id,
  o.order_date,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  p.name AS product_name,
  oi.quantity,
  oi.unit_price,
  ROUND(oi.quantity * oi.unit_price, 2) AS line_total
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.order_id = 1
ORDER BY p.product_id;

-- Q02 | Revenue by category for paid/shipped orders | JOIN + GROUP BY + HAVING
SELECT
  c.category_id,
  c.name AS category_name,
  ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM categories AS c
JOIN products AS p ON p.category_id = c.category_id
JOIN order_items AS oi ON oi.product_id = p.product_id
JOIN orders AS o ON o.order_id = oi.order_id
WHERE o.status IN ('paid', 'shipped')
GROUP BY c.category_id, c.name
HAVING revenue >= 100
ORDER BY revenue DESC;

-- Q03 | Monthly revenue from completed payments | date aggregation + SUM
SELECT
  DATE_FORMAT(paid_at, '%Y-%m') AS revenue_month,
  COUNT(*) AS completed_payments,
  ROUND(SUM(amount), 2) AS revenue
FROM payments
WHERE status = 'completed'
GROUP BY revenue_month
ORDER BY revenue_month;

-- Q04 | Top five customers by completed payments | aggregation + LIMIT
SELECT
  c.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  ROUND(SUM(p.amount), 2) AS total_paid
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
JOIN payments AS p ON p.order_id = o.order_id
WHERE p.status = 'completed'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_paid DESC
LIMIT 5;

-- Q05 | Products that have never been ordered | NOT EXISTS
SELECT p.product_id, p.sku, p.name, p.stock_qty
FROM products AS p
WHERE NOT EXISTS (
  SELECT 1
  FROM order_items AS oi
  WHERE oi.product_id = p.product_id
)
ORDER BY p.product_id;

-- Q06 | Customers with no order in the dataset's last 90 days | anchored subquery
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customers AS c
WHERE NOT EXISTS (
  SELECT 1
  FROM orders AS o
  WHERE o.customer_id = c.customer_id
    AND o.order_date >= DATE_SUB(
      (SELECT MAX(order_date) FROM orders),
      INTERVAL 90 DAY
    )
)
ORDER BY c.customer_id;

-- Q07 | Non-cancelled orders with an outstanding balance | derived tables + COALESCE
SELECT
  o.order_id,
  o.status,
  ROUND(totals.order_total, 2) AS order_total,
  ROUND(COALESCE(paid.paid_total, 0), 2) AS paid_total,
  ROUND(totals.order_total - COALESCE(paid.paid_total, 0), 2) AS balance
FROM orders AS o
JOIN (
  SELECT order_id, SUM(quantity * unit_price) AS order_total
  FROM order_items
  GROUP BY order_id
) AS totals ON totals.order_id = o.order_id
LEFT JOIN (
  SELECT order_id, SUM(amount) AS paid_total
  FROM payments
  WHERE status = 'completed'
  GROUP BY order_id
) AS paid ON paid.order_id = o.order_id
WHERE o.status <> 'cancelled'
  AND totals.order_total > COALESCE(paid.paid_total, 0)
ORDER BY o.order_id;

-- Q08 | Products at or below their reorder level | complex filter + sorting
SELECT product_id, sku, name, stock_qty, reorder_level
FROM products
WHERE stock_qty <= reorder_level
ORDER BY stock_qty ASC, product_id;

-- C04 | Cancel unpaid order 30 | transaction + guarded DELETE + CASCADE evidence
-- shortcut: references seed payment 24 directly; general cancellation belongs in a
-- stored procedure that removes non-completed attempts and validates the outcome.
-- The failed payment attempt is removed first; a completed payment would block the order delete.
START TRANSACTION;

DELETE FROM payments
WHERE payment_id = 24 AND order_id = 30 AND status = 'failed';

DELETE FROM orders
WHERE order_id = 30
  AND status = 'pending'
  AND NOT EXISTS (
    SELECT 1
    FROM payments
    WHERE order_id = 30 AND status = 'completed'
  );

COMMIT;

SELECT order_id FROM orders WHERE order_id = 30;
SELECT COUNT(*) AS remaining_items_for_order_30
FROM order_items
WHERE order_id = 30;