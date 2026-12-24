# Week 1 — SQL Corporate Queries

## Objective

Solve 15 retail business queries using SQL Server (T-SQL), covering filtering, aggregation, joins, common table expressions (CTEs), conditional logic, data quality checks and window functions.

## Dataset

The exercise uses the Week 1 retail dataset with four tables:

| Table | Columns |
| --- | --- |
| customers | customer_id, name, city, state, signup_date, segment |
| products | product_id, category, product_name, unit_price |
| orders | order_id, customer_id, order_date, status, payment_method |
| order_items | order_id, product_id, quantity, unit_price, discount |

## Query coverage

| Section | Questions | Topics |
| --- | --- | --- |
| A. Select and filter | Q1–Q3 | WHERE, AND, date ranges, ORDER BY |
| B. Summarize with aggregates | Q4–Q6 | COUNT, SUM, GROUP BY, date functions |
| C. Combine tables | Q7–Q9 | TOP, INNER JOIN, LEFT JOIN |
| D. Add business logic | Q10–Q13 | CTE, AVG, HAVING, CASE, COUNT DISTINCT |
| E. Check the data | Q14–Q15 | NULL handling, duplicate detection, ROW_NUMBER |

## Execution

1. Open SQL Server Management Studio (SSMS) or Azure SQL Query Editor.
2. Select the database containing the four retail tables.
3. Open `queries.sql`.
4. Run the entire script or execute individual queries in sequence.
5. Review the results; Q14 produces two separate result sets.

## Business rules and assumptions

- Net line revenue = `quantity * unit_price * (1 - discount)`.
- Discount is stored as a fraction; for example, `0.10` represents 10%.
- Revenue and completed-order metrics include only orders with status `Completed`, unless the request specifies otherwise.
- Q1 uses Texas and Q2 uses Electronics as permitted example choices.
- Q3 uses an inclusive start and exclusive end date to include all of January 2026.
- Q6 groups by both year and month to avoid mixing years.
- Q9 considers orders of any status when identifying customers who have never ordered.
- Q10 and Q12 aggregate line revenue to order level before calculating averages or bands. Completed orders without matching item rows are excluded by the inner join.
- Q12 bands are Small (< 1,000), Medium (1,000–5,000 inclusive), and Large (> 5,000).
- Q11 and Q13 use distinct IDs to prevent inflated entity counts from joins. Q13 follows the exercise's completed-order inner-join scope, excluding segments without matching completed order items.
- Q14 reports duplicate order IDs and counts item rows meeting either specified invalid condition. Null quantities are not included unless the product ID is also null, following the stated predicate.
- Q15 includes all order statuses and uses descending order ID to break ties on order date.
- Revenue queries use the raw source rows as in the supplied model solutions; duplicate or null records are not silently corrected. Actual totals depend on the loaded dataset and should be checked alongside Q14.

## Files

- `queries.sql` — all 15 queries in T-SQL.
- `README.md` — execution instructions, query coverage and assumptions.
