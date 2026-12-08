-- =====================================================
-- Library Management System - Database Schema
-- Author: Salwa Chaib
-- Engine: SQLite (compatible with MySQL / PostgreSQL with minor changes)
-- =====================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS members;

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name          VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE authors (
    author_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name     VARCHAR(120) NOT NULL,
    country       VARCHAR(60)
);

CREATE TABLE books (
    book_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    isbn          VARCHAR(20) NOT NULL UNIQUE,
    title         VARCHAR(200) NOT NULL,
    category_id   INTEGER NOT NULL,
    published_year INTEGER CHECK (published_year BETWEEN 1450 AND 2100),
    total_copies  INTEGER NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Many-to-many: a book can have several authors
CREATE TABLE book_authors (
    book_id       INTEGER NOT NULL,
    author_id     INTEGER NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id)   REFERENCES books(book_id)   ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

CREATE TABLE members (
    member_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    city          VARCHAR(60),
    joined_on     DATE NOT NULL DEFAULT (DATE('now'))
);

CREATE TABLE loans (
    loan_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    book_id       INTEGER NOT NULL,
    member_id     INTEGER NOT NULL,
    loan_date     DATE NOT NULL,
    due_date      DATE NOT NULL,
    return_date   DATE,
    CHECK (due_date >= loan_date),
    CHECK (return_date IS NULL OR return_date >= loan_date),
    FOREIGN KEY (book_id)   REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- Indexes for the most frequent lookups
CREATE INDEX idx_books_category ON books(category_id);
CREATE INDEX idx_loans_member   ON loans(member_id);
CREATE INDEX idx_loans_book     ON loans(book_id);
CREATE INDEX idx_loans_open     ON loans(return_date);

-- View: how many copies of each book are available right now
DROP VIEW IF EXISTS v_book_availability;
CREATE VIEW v_book_availability AS
SELECT
    b.book_id,
    b.title,
    b.total_copies,
    COUNT(l.loan_id)                       AS copies_on_loan,
    b.total_copies - COUNT(l.loan_id)      AS copies_available
FROM books b
LEFT JOIN loans l
       ON l.book_id = b.book_id AND l.return_date IS NULL
GROUP BY b.book_id, b.title, b.total_copies;

-- Trigger: refuse a new loan when no copy is available
DROP TRIGGER IF EXISTS trg_check_availability;
CREATE TRIGGER trg_check_availability
BEFORE INSERT ON loans
WHEN NEW.return_date IS NULL
 AND (SELECT copies_available FROM v_book_availability WHERE book_id = NEW.book_id) <= 0
BEGIN
    SELECT RAISE(ABORT, 'No copy of this book is available');
END;
