-- Week 1 SQL Exercise Set: 15 Corporate Queries
-- SQL Server (T-SQL)

-- Q1. Regional customer list: Customers in Texas, alphabetically by name.
SELECT customer_id, name, city, segment
FROM customers
WHERE state = 'Texas'
ORDER BY name;

-- Q2. Premium product list: Electronics products priced above 500, most expensive first.
SELECT product_id, product_name, category, unit_price
FROM products
WHERE category = 'Electronics'
  AND unit_price > 500
ORDER BY unit_price DESC;

-- Q3. Monthly order extract: Non-cancelled orders placed in January 2026.
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE order_date >= '2026-01-01'
  AND order_date < '2026-02-01'
  AND status <> 'Cancelled';

-- Q4. Order status report: Count orders in each status, largest group first.
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- Q5. Net revenue by category: Completed-order revenue by product category.
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS net_revenue
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY net_revenue DESC;

-- Q6. Monthly revenue trend: Completed-order revenue by calendar year and month.
SELECT
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS net_revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY order_year, order_month;

-- Q7. Top 10 products: Products with the highest net revenue and their units sold.
SELECT TOP (10)
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS net_revenue
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.status = 'Completed'
GROUP BY p.product_name
ORDER BY net_revenue DESC;

-- Q8. Order listing with customer details: 20 most recent orders with customer name and city.
SELECT TOP (20)
    o.order_id,
    o.order_date,
    c.name,
    c.city,
    o.status
FROM orders AS o
INNER JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC, o.order_id DESC;

-- Q9. Customers with no orders: Customers who have never placed an order.
SELECT c.customer_id, c.name, c.signup_date
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q10. Average order value: Average net value of a completed order.
;WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_value
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id
)
SELECT AVG(order_value) AS avg_order_value
FROM order_totals;

-- Q11. Repeat customers: Customers with more than one completed order.
SELECT
    c.customer_id,
    c.name,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.name
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY order_count DESC;

-- Q12. Order size bands: Count completed orders in Small, Medium and Large value bands.
;WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_value
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id
),
banded_orders AS (
    SELECT
        CASE
            WHEN order_value < 1000 THEN 'Small'
            WHEN order_value <= 5000 THEN 'Medium'
            ELSE 'Large'
        END AS order_band
    FROM order_totals
)
SELECT order_band, COUNT(*) AS order_count
FROM banded_orders
GROUP BY order_band;

-- Q13. Segment summary: Completed-order customers, orders and net revenue by segment.
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(DISTINCT o.order_id) AS orders,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS net_revenue
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY c.segment;

-- Q14. Data quality check: Duplicate order IDs and invalid order-item keys or quantities.
-- Result set 1: Order IDs appearing more than once.
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Result set 2: Rows with a null product ID or a quantity of zero or below.
SELECT COUNT(*) AS bad_rows
FROM order_items
WHERE product_id IS NULL
   OR quantity <= 0;

-- Q15. Latest order per customer: Most recent order and date for each customer.
;WITH ranked_orders AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC, order_id DESC
        ) AS rn
    FROM orders
)
SELECT customer_id, order_id, order_date
FROM ranked_orders
WHERE rn = 1;
