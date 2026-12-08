-- =====================================================
-- Sample data for the Library Management System
-- =====================================================

INSERT INTO categories (name) VALUES
    ('Computer Science'),
    ('Networks'),
    ('Databases'),
    ('Literature'),
    ('Education');

INSERT INTO authors (full_name, country) VALUES
    ('Andrew S. Tanenbaum', 'Netherlands'),
    ('Abraham Silberschatz', 'USA'),
    ('Henry F. Korth',       'USA'),
    ('Donald Knuth',         'USA'),
    ('Tahar Ben Jelloun',    'Morocco'),
    ('Leila Slimani',        'Morocco'),
    ('Paulo Freire',         'Brazil');

INSERT INTO books (isbn, title, category_id, published_year, total_copies) VALUES
    ('978-0132126953', 'Computer Networks',                   2, 2010, 3),
    ('978-0073523323', 'Database System Concepts',            3, 2010, 2),
    ('978-0201896831', 'The Art of Computer Programming',     1, 1997, 1),
    ('978-0133591620', 'Modern Operating Systems',            1, 2014, 2),
    ('978-2020238137', 'L''Enfant de sable',                  4, 1985, 2),
    ('978-2070196678', 'Chanson douce',                       4, 2016, 1),
    ('978-0826412768', 'Pedagogy of the Oppressed',           5, 1970, 1);

INSERT INTO book_authors (book_id, author_id) VALUES
    (1, 1), (2, 2), (2, 3), (3, 4), (4, 1), (5, 5), (6, 6), (7, 7);

INSERT INTO members (full_name, email, city, joined_on) VALUES
    ('Youssef Amrani',  'youssef.amrani@example.com', 'Kenitra',    '2025-09-01'),
    ('Imane Bennani',   'imane.bennani@example.com',  'Rabat',      '2025-10-12'),
    ('Omar El Idrissi', 'omar.idrissi@example.com',   'Casablanca', '2026-01-20'),
    ('Sara Tazi',       'sara.tazi@example.com',      'Kenitra',    '2026-03-05'),
    ('Karim Alaoui',    'karim.alaoui@example.com',   'Fes',        '2026-06-18');

INSERT INTO loans (book_id, member_id, loan_date, due_date, return_date) VALUES
    (1, 1, '2026-10-01', '2026-10-15', '2026-10-14'),
    (2, 1, '2026-11-02', '2026-11-16', NULL),          -- overdue
    (1, 2, '2026-11-20', '2026-12-04', NULL),          -- overdue
    (3, 3, '2026-11-25', '2026-12-09', NULL),
    (5, 4, '2026-09-10', '2026-09-24', '2026-09-30'),  -- returned late
    (6, 4, '2026-12-01', '2026-12-15', NULL),
    (4, 5, '2026-11-10', '2026-11-24', '2026-11-22'),
    (1, 3, '2026-12-02', '2026-12-16', NULL),
    (7, 2, '2026-08-01', '2026-08-15', '2026-08-15');
