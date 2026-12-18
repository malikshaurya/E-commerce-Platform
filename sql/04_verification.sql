-- B103 E-commerce database — verification checks.
-- Run fourth on a freshly created and seeded database after 03_queries.sql.
-- Positive checks print PASS/FAIL. Negative tests T01-T05 are commented and
-- must be run one at a time because they intentionally raise errors.

USE b103_ecommerce;

-- T01 (expected error 1062): duplicate customer email.
-- INSERT INTO customers (first_name, last_name, email)
-- VALUES ('Duplicate', 'Email', 'aisha.khan@example.com');

-- T02 (expected error 1452): product references a missing category.
-- INSERT INTO products (category_id, sku, name, unit_price, stock_qty, reorder_level)
-- VALUES (999, 'BAD-001', 'Invalid Category Product', 1.00, 1, 1);

-- T03 (expected error 3819 on MySQL / 4025 on MariaDB): zero quantity.
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (1, 19, 0, 15.00);

-- T04 (expected error 3819 on MySQL / 4025 on MariaDB): negative price.
-- INSERT INTO products (category_id, sku, name, unit_price, stock_qty, reorder_level)
-- VALUES (1, 'BAD-002', 'Negative Price Product', -1.00, 1, 1);

-- T05 (expected error 1451): category 1 is still referenced by products.
-- DELETE FROM categories WHERE category_id = 1;

-- T06 | No orphan order items after C04 cascades from order to items.
SELECT IF(
  (SELECT COUNT(*)
   FROM order_items AS oi
   LEFT JOIN orders AS o ON o.order_id = oi.order_id
   WHERE o.order_id IS NULL) = 0,
  'PASS', 'FAIL'
) AS T06_no_orphan_items;

-- T07 | C02 inserted two items on customer 1's newest order and stock stayed valid.
SELECT IF(
  (SELECT COUNT(*)
   FROM order_items
   WHERE order_id = (SELECT MAX(order_id) FROM orders WHERE customer_id = 1)
     AND product_id IN (1, 2)) = 2
  AND (SELECT COUNT(*) FROM products WHERE stock_qty < 0) = 0,
  'PASS', 'FAIL'
) AS T07_order_transaction;

-- T08 | Order 1 total matches the hand-calculated 999.00 + 19.99 = 1018.99.
SELECT IF(
  ABS((SELECT SUM(quantity * unit_price)
       FROM order_items WHERE order_id = 1) - 1018.99) < 0.001,
  'PASS', 'FAIL'
) AS T08_order_1_hand_total;

-- T09 | Completed-payment detail reconciles to the Q03 monthly total.
SELECT IF(
  ABS(
    (SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'completed')
    -
    (SELECT COALESCE(SUM(month_total), 0)
     FROM (
       SELECT SUM(amount) AS month_total
       FROM payments
       WHERE status = 'completed'
       GROUP BY DATE_FORMAT(paid_at, '%Y-%m')
     ) AS monthly)
  ) < 0.001,
  'PASS', 'FAIL'
) AS T09_monthly_payment_reconciliation;

-- T10 | Expected counts after C01 adds a customer, C02 adds an order,
-- and C04 removes seed order 30 plus its failed payment.
SELECT IF(
  (SELECT COUNT(*) FROM categories) = 6
  AND (SELECT COUNT(*) FROM products) = 20
  AND (SELECT COUNT(*) FROM customers) = 16
  AND (SELECT COUNT(*) FROM orders) = 30
  AND (SELECT COUNT(*) FROM order_items) = 60
  AND (SELECT COUNT(*) FROM payments) = 30,
  'PASS', 'FAIL'
) AS T10_expected_row_counts;

-- Supporting output for the report: final counts and edge cases.
SELECT
  (SELECT COUNT(*) FROM categories) AS categories,
  (SELECT COUNT(*) FROM products) AS products,
  (SELECT COUNT(*) FROM customers) AS customers,
  (SELECT COUNT(*) FROM orders) AS orders,
  (SELECT COUNT(*) FROM order_items) AS order_items,
  (SELECT COUNT(*) FROM payments) AS payments;

SELECT product_id, stock_qty FROM products WHERE product_id IN (1, 2) ORDER BY product_id;