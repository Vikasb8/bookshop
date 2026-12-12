# Bookshop Sales Analysis

A beginner-friendly SQLite project for analyzing four months of sales for a
small online bookshop. Practice filtering, grouping, joins, set operations,
common table expressions, window functions, and month-over-month analysis.

The project contains fictional data for 16 customers, 17 books, 56 orders,
and 103 order lines covering January through April 2025.

## What you will learn

This is a guided SQL practice project for complete beginners and early
intermediate learners. The exercises introduce concepts in a practical order:

1. Selecting columns and filtering rows
2. Sorting and limiting result sets
3. Counting, grouping, and aggregating values
4. Joining customer, order, item, and book tables
5. Using subqueries and `NOT EXISTS`
6. Using common table expressions (`WITH`)
7. Ranking results and comparing rows with window functions

The project uses one small, consistent dataset so you can focus on SQL rather
than setup. Currency is stored as integer cents to avoid decimal rounding
errors.

## Requirements

- [SQLite 3.31 or newer](https://www.sqlite.org/download.html) for window-function
  support
- A SQLite editor such as DB Browser for SQLite, or the SQLite command-line tool

## Quick start

Open `bookshop.db` in a SQLite editor and use its query panel.

Alternatively, use the SQLite command-line tool from the project directory:

```sh
sqlite3 -header -column bookshop.db
```

Try this first query. It should return 56 orders:

```sql
SELECT COUNT(*) AS order_count FROM orders;
```

## Rebuild the database

Create a fresh database with the included schema and sample data:

```sh
sqlite3 bookshop.db < setup.sql
```

On Windows PowerShell, redirecting the file with `<` is not supported by all
PowerShell versions. Use the SQLite shell instead:

```powershell
sqlite3 bookshop.db
```

```sh
sqlite> .read setup.sql
sqlite> .tables
sqlite> .quit
```

You can also open [setup.sql](setup.sql) in a SQLite editor and execute the
whole script. The script is rerunnable and replaces the project tables.

## Project files

| File | Purpose |
| --- | --- |
| [README.md](README.md) | Project overview and exercises |
| [setup.sql](setup.sql) | Schema and sample data |
| [solutions.sql](solutions.sql) | Worked SQL answers |
| [bookshop.db](bookshop.db) | Ready-to-query SQLite database |

## Recommended learning flow

1. Open the database and run the `COUNT(*)` example above.
2. Read the table descriptions and join relationships in the data section
   below.
3. Complete exercises 1-4 before looking at the worked answers.
4. Move to exercises 5-8, then try the ranking and window-function exercises.
5. Write the capstone note in your own words using the query results.
6. Rebuild the database if you change it while practicing.

There is no automatic grader. Each exercise includes a result to check
yourself, making this project suitable for self-study or coursework.

## Worked solutions

Run individual answers in a query editor, or run the complete solution file:

```sh
sqlite3 -header -column bookshop.db < solutions.sql
```

Solutions are in [solutions.sql](solutions.sql).

## Understand the data

| Table | What each row represents | Key columns |
| --- | --- | --- |
| `customers` | One customer | `customer_id`, `name`, `city` |
| `books` | One book in the catalog | `book_id`, `title`, `category`, `list_price_cents` |
| `orders` | One order placed by a customer | `order_id`, `customer_id`, `order_date`, `status` |
| `order_items` | One book on an order, possibly with several copies | `order_id`, `book_id`, `quantity`, `unit_price_cents` |

Join `customers` to `orders` on `customer_id`, `orders` to `order_items` on `order_id`, and `order_items` to `books` on `book_id`.

Use all orders when counting statuses. For sales, revenue, and purchase activity, use only `completed` orders. Line revenue in US cents is `quantity * unit_price_cents`. Some orders used discounts, so use the recorded sale price from `order_items` for revenue. Dates use `YYYY-MM-DD`, and all four months have completed sales.

## Beginner exercises

| # | Task | Check your result |
| --- | --- | --- |
| 1 | List fiction titles with a list price of $15.00 or less. Return the title and price in cents. Sort by price, then title. | 3 books. |
| 2 | List the order ID and date for each completed order placed in March 2025. Sort by date, then ID. | 13 orders, starting with order 1029. |
| 3 | Count orders in each status across the whole dataset. Sort by status. | 49 completed orders. |
| 4 | Build a receipt for order 1029. Show each book title, quantity, unit price in cents, and line total in cents. Sort by title. | 3 lines that sum to 8,894 cents. |

## Intermediate exercises

| # | Task | Check your result |
| --- | --- | --- |
| 5 | For each month, report the number of completed orders, copies sold, and revenue in cents. Sort chronologically. | March had 13 completed orders and 68,255 cents in revenue. |
| 6 | Find customers with at least two completed orders. Show each customer’s name, completed order count, and total spend in cents. Sort by total spend descending, then customer ID. | 13 customers qualify. |
| 7 | Find customers with zero completed orders, including customers with pending or cancelled orders. Return customer ID and name, sorted by ID. | 3 customers qualify. |
| 8 | Show every catalog title with zero completed copies sold. Include the book ID, title, and copies sold as zero. Sort by book ID. | 2 titles qualify. |
| 9 | Find the top-selling book in each category by completed copies sold. Include every tied winner. Show category, title, and copies sold, sorted by category and title. | 5 rows. The Kids category has two winners. |
| 10 | Extend the monthly revenue query to show the prior month’s revenue and the percentage change, rounded to two decimals. Leave both comparison columns `NULL` for the first month. | February revenue fell by 15.40%. |

If a join gives you more rows than expected, check what each row represents. For exercise 5, an order with three different books appears on three joined rows. For exercises 7 and 8, build a list of completed purchases first or use `NOT EXISTS`. For exercise 9, aggregate by book before ranking within each category. For exercise 10, aggregate by month before using `LAG()`.

## Capstone

Write a short note to the shop owner using your query results. Identify the strongest month by revenue, describe how revenue changed the following month, and name the two tied Kids bestsellers. Include the revenue in dollars, the percentage change, and the number of copies sold for each tied title. A worked example follows the queries in `solutions.sql`.
