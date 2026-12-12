-- Bookshop Sales Analysis
-- Run these queries against bookshop.db or a database built with setup.sql.

-- 1. Fiction books priced at $15.00 or less.
SELECT title, list_price_cents
FROM books
WHERE category = 'Fiction'
  AND list_price_cents <= 1500
ORDER BY list_price_cents, title;

-- 2. Completed orders in March 2025.
SELECT order_id, order_date
FROM orders
WHERE status = 'completed'
  AND order_date >= '2025-03-01'
  AND order_date < '2025-04-01'
ORDER BY order_date, order_id;

-- 3. Order counts by status.
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY status;

-- 4. Receipt for order 1029.
SELECT
    b.title,
    i.quantity,
    i.unit_price_cents,
    i.quantity * i.unit_price_cents AS line_total_cents
FROM order_items AS i
JOIN books AS b ON b.book_id = i.book_id
WHERE i.order_id = 1029
ORDER BY b.title;

-- 5. Monthly completed orders, copies sold, and revenue.
SELECT
    substr(o.order_date, 1, 7) AS month,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(i.quantity) AS copies_sold,
    SUM(i.quantity * i.unit_price_cents) AS revenue_cents
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY substr(o.order_date, 1, 7)
ORDER BY month;

-- 6. Customers with at least two completed orders.
SELECT
    c.name,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(i.quantity * i.unit_price_cents) AS total_spend_cents
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
JOIN order_items AS i ON i.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.name
HAVING COUNT(DISTINCT o.order_id) >= 2
ORDER BY total_spend_cents DESC, c.customer_id;

-- 7. Customers with zero completed orders.
SELECT c.customer_id, c.name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'completed'
)
ORDER BY c.customer_id;

-- 8. Books with zero completed copies sold.
WITH completed_book_sales AS (
    SELECT i.book_id, SUM(i.quantity) AS copies_sold
    FROM order_items AS i
    JOIN orders AS o ON o.order_id = i.order_id
    WHERE o.status = 'completed'
    GROUP BY i.book_id
)
SELECT b.book_id, b.title, COALESCE(s.copies_sold, 0) AS copies_sold
FROM books AS b
LEFT JOIN completed_book_sales AS s ON s.book_id = b.book_id
WHERE s.book_id IS NULL
ORDER BY b.book_id;

-- 9. Bestsellers in each category, including ties.
WITH book_sales AS (
    SELECT b.book_id, b.category, b.title, SUM(i.quantity) AS copies_sold
    FROM books AS b
    JOIN order_items AS i ON i.book_id = b.book_id
    JOIN orders AS o ON o.order_id = i.order_id
    WHERE o.status = 'completed'
    GROUP BY b.book_id, b.category, b.title
),
ranked_books AS (
    SELECT
        category,
        title,
        copies_sold,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY copies_sold DESC
        ) AS sales_rank
    FROM book_sales
)
SELECT category, title, copies_sold
FROM ranked_books
WHERE sales_rank = 1
ORDER BY category, title;

-- 10. Month-over-month revenue change.
WITH monthly_sales AS (
    SELECT
        substr(o.order_date, 1, 7) AS month,
        SUM(i.quantity * i.unit_price_cents) AS revenue_cents
    FROM orders AS o
    JOIN order_items AS i ON i.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY substr(o.order_date, 1, 7)
),
with_prior_month AS (
    SELECT
        month,
        revenue_cents,
        LAG(revenue_cents) OVER (ORDER BY month) AS prior_revenue_cents
    FROM monthly_sales
)
SELECT
    month,
    revenue_cents,
    prior_revenue_cents,
    ROUND(
        100.0 * (revenue_cents - prior_revenue_cents) / NULLIF(prior_revenue_cents, 0),
        2
    ) AS revenue_change_pct
FROM with_prior_month
ORDER BY month;

-- Capstone example
-- March was our strongest month at $682.55 in completed sales.
-- Revenue fell 49.78% in April to $342.77. Pip and the Paper Moon
-- and The Kite Club tied for first in Kids, selling 10 copies each.
