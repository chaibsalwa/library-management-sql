# Library Management System — SQL Database

A relational database for a small library: books, authors, categories, members and loans.
It covers database design (normalization, keys, constraints), business rules enforced in the
database itself (a view and a trigger), and reporting queries (joins, aggregations, subqueries,
CTEs and window functions).

**Author:** Salwa Chaib · Software Engineer
**Stack:** SQL (SQLite, portable to MySQL / PostgreSQL) · Python 3 (runner script)

## Data model

```
categories 1───* books *───* authors        (through book_authors)
                  │
                  1
                  │
                  *
members 1───────* loans
```

| Table          | Purpose                                         |
|----------------|-------------------------------------------------|
| `categories`   | Book categories (Networks, Databases, ...)      |
| `authors`      | Authors and their country                       |
| `books`        | Catalogue with ISBN, year and number of copies  |
| `book_authors` | Many-to-many link between books and authors     |
| `members`      | Library members                                 |
| `loans`        | Who borrowed what, when it is due, when returned|

## Rules enforced by the database

- Primary keys, foreign keys, `UNIQUE` on ISBN and e-mail
- `CHECK` constraints: valid publication year, no negative copies, due date after loan date
- **View `v_book_availability`**: copies on loan and copies available for every book
- **Trigger `trg_check_availability`**: refuses a new loan when no copy is left
- Indexes on the columns used by the reports

## Reports included (`queries.sql`)

1. Available books with their authors
2. Overdue loans and number of days late
3. Late fee per member (2 MAD per day)
4. Most borrowed books — ranking with `RANK() OVER`
5. Loans per category
6. Members who always returned on time — subquery
7. Monthly activity with running total — CTE + window function

## How to run

```bash
python run.py
```

This creates `library.db`, loads the schema and the sample data, and prints every report.
You can also run the files directly:

```bash
sqlite3 library.db < schema.sql
sqlite3 library.db < seed.sql
sqlite3 library.db < queries.sql
```

## Sample output

```
=== 2. Overdue loans and how many days late they are ===
full_name | email | title | due_date | days_late
Youssef Amrani | youssef.amrani@example.com | Database System Concepts | 2026-11-16 | 22
Imane Bennani | imane.bennani@example.com | Computer Networks | 2026-12-04 | 4

=== 3. Late fee per member (2 MAD per day late, returned or not) ===
full_name | late_fee_mad
Youssef Amrani | 44
Sara Tazi | 12
Imane Bennani | 8
```

Trying to borrow a book with no copy left:

```
Error: No copy of this book is available
```
