-- =====================================================
-- Useful queries for the Library Management System
-- (dates are compared to a fixed "today" so results are reproducible)
-- =====================================================

-- 1. Books currently available, with their authors
SELECT
    v.title,
    GROUP_CONCAT(a.full_name, ', ') AS authors,
    v.copies_available
FROM v_book_availability v
JOIN book_authors ba ON ba.book_id = v.book_id
JOIN authors a       ON a.author_id = ba.author_id
WHERE v.copies_available > 0
GROUP BY v.book_id, v.title, v.copies_available
ORDER BY v.title;

-- 2. Overdue loans and how many days late they are
SELECT
    m.full_name,
    m.email,
    b.title,
    l.due_date,
    CAST(JULIANDAY('2026-12-08') - JULIANDAY(l.due_date) AS INTEGER) AS days_late
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b   ON b.book_id   = l.book_id
WHERE l.return_date IS NULL
  AND l.due_date < '2026-12-08'
ORDER BY days_late DESC;

-- 3. Late fee per member (2 MAD per day late, returned or not)
SELECT
    m.full_name,
    SUM(
        MAX(0, CAST(JULIANDAY(COALESCE(l.return_date, '2026-12-08'))
                  - JULIANDAY(l.due_date) AS INTEGER))
    ) * 2 AS late_fee_mad
FROM members m
JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
HAVING late_fee_mad > 0
ORDER BY late_fee_mad DESC;

-- 4. Most borrowed books (ranking with a window function)
SELECT
    b.title,
    COUNT(l.loan_id) AS times_borrowed,
    RANK() OVER (ORDER BY COUNT(l.loan_id) DESC) AS popularity_rank
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY popularity_rank, b.title;

-- 5. Loans per category
SELECT
    c.name AS category,
    COUNT(l.loan_id) AS total_loans
FROM categories c
LEFT JOIN books b ON b.category_id = c.category_id
LEFT JOIN loans l ON l.book_id     = b.book_id
GROUP BY c.category_id, c.name
ORDER BY total_loans DESC;

-- 6. Members who never returned a book late (subquery)
SELECT full_name, city
FROM members
WHERE member_id NOT IN (
    SELECT member_id
    FROM loans
    WHERE COALESCE(return_date, '2026-12-08') > due_date
)
ORDER BY full_name;

-- 7. Monthly activity report (CTE)
WITH monthly AS (
    SELECT STRFTIME('%Y-%m', loan_date) AS month, COUNT(*) AS loans
    FROM loans
    GROUP BY month
)
SELECT month, loans,
       SUM(loans) OVER (ORDER BY month) AS running_total
FROM monthly
ORDER BY month;
