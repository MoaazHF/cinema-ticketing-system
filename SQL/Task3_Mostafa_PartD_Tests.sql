/* ============================================================================
   Project 12: Cinema Ticketing System
   Course:     Database Systems 2 (Oracle SQL & PL/SQL)
   Member:     Mostafa
   Part:       Task 3, Part (d) - Function Test Script
   Owner:      USER1 (Pluggable DB: FREEPDB1)

   Prerequisites:
     Run AFTER Task3_Mostafa_PartD_Functions.sql as USER1 on FREEPDB1
     (and after Mariam Task 1 + Sama Task 2).

   Note on Screenshots:
     Execute each SELECT statement in SQL Developer / SQLcl / SQL*Plus as USER1
     and capture a screenshot of each statement's output.
   ============================================================================ */


-- ============================================================================
-- 1. Tests for FN_AVG_PRICE_BY_GENRE
-- ============================================================================

-- Run by: USER1 - Test FN_AVG_PRICE_BY_GENRE with real data ('Sci-Fi': Tickets 1 & 2 = 150 each; Ticket 5 is CANCELLED so excluded -> expected 150)
SELECT FN_AVG_PRICE_BY_GENRE('Sci-Fi') AS avg_scifi_price
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_AVG_PRICE_BY_GENRE('Sci-Fi') output]

-- Run by: USER1 - Test FN_AVG_PRICE_BY_GENRE with real data ('Romance': Ticket 3 = 120 -> expected 120)
SELECT FN_AVG_PRICE_BY_GENRE('Romance') AS avg_romance_price
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_AVG_PRICE_BY_GENRE('Romance') output]

-- Run by: USER1 - Test FN_AVG_PRICE_BY_GENRE when genre exists in MOVIES ('Drama') but has no tickets -> expected 0
SELECT FN_AVG_PRICE_BY_GENRE('Drama') AS avg_drama_price
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_AVG_PRICE_BY_GENRE('Drama') output]

-- Run by: USER1 - Test FN_AVG_PRICE_BY_GENRE when genre does not exist ('Comedy') -> expected 0
SELECT FN_AVG_PRICE_BY_GENRE('Comedy') AS avg_comedy_price
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_AVG_PRICE_BY_GENRE('Comedy') output]


-- ============================================================================
-- 2. Tests for FN_CUSTOMER_TOTAL_SPENDING
-- ============================================================================

-- Run by: USER1 - Test FN_CUSTOMER_TOTAL_SPENDING with real data (CustomerID 1 Ahmed Mohamed: Ticket 1 VALID = 150 -> expected 150)
SELECT FN_CUSTOMER_TOTAL_SPENDING(1) AS customer1_spending
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_CUSTOMER_TOTAL_SPENDING(1) output]

-- Run by: USER1 - Test FN_CUSTOMER_TOTAL_SPENDING with real data (CustomerID 4 Sara Mahmoud: Ticket 4 USED = 100 -> expected 100)
SELECT FN_CUSTOMER_TOTAL_SPENDING(4) AS customer4_spending
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_CUSTOMER_TOTAL_SPENDING(4) output]

-- Run by: USER1 - Test FN_CUSTOMER_TOTAL_SPENDING when customer's only ticket is CANCELLED (CustomerID 5 Youssef Adel: Ticket 5 CANCELLED -> expected 0)
SELECT FN_CUSTOMER_TOTAL_SPENDING(5) AS customer5_cancelled_only
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_CUSTOMER_TOTAL_SPENDING(5) output]

-- Run by: USER1 - Test FN_CUSTOMER_TOTAL_SPENDING when customer has no tickets / does not exist (CustomerID 999 -> expected 0)
SELECT FN_CUSTOMER_TOTAL_SPENDING(999) AS unknown_customer_spending
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_CUSTOMER_TOTAL_SPENDING(999) output]


-- ============================================================================
-- 3. Tests for FN_MOST_WATCHED_MOVIE (including tie-break demonstration)
-- ============================================================================

-- Run by: USER1 - Test FN_MOST_WATCHED_MOVIE with real data (Inception has 2 non-cancelled tickets -> expected 'Inception')
SELECT FN_MOST_WATCHED_MOVIE() AS most_watched_movie
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_MOST_WATCHED_MOVIE() on seed data output]

-- Tie-break demonstration (temporary rows rolled back at the end):
-- Seed data has Inception (MovieID 1) = 2 tickets, Titanic (MovieID 2) = 1, The Conjuring (MovieID 3) = 1.
-- Adding 2 VALID tickets for Titanic (MovieID 2 -> total 3) and 2 VALID tickets for The Conjuring (MovieID 3 -> total 3)
-- creates a 3-vs-3 tie between MovieID 2 and MovieID 3.
-- Because ties resolve to the smallest MovieID, FN_MOST_WATCHED_MOVIE() must return 'Titanic'.
-- Fixed TicketIDs 9001..9004 are used so tickets_seq is not incremented, and ROLLBACK restores the seed data.

-- Run by: USER1 - Insert temporary tie-break ticket 1 for Titanic (MovieID 2)
INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (9001, 2, 1, TO_DATE('2026-12-10 18:00', 'YYYY-MM-DD HH24:MI'), 120, 'VALID');

-- Run by: USER1 - Insert temporary tie-break ticket 2 for Titanic (MovieID 2)
INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (9002, 2, 2, TO_DATE('2026-12-10 18:00', 'YYYY-MM-DD HH24:MI'), 120, 'VALID');

-- Run by: USER1 - Insert temporary tie-break ticket 1 for The Conjuring (MovieID 3)
INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (9003, 3, 1, TO_DATE('2026-12-10 20:00', 'YYYY-MM-DD HH24:MI'), 100, 'VALID');

-- Run by: USER1 - Insert temporary tie-break ticket 2 for The Conjuring (MovieID 3)
INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (9004, 3, 2, TO_DATE('2026-12-10 20:00', 'YYYY-MM-DD HH24:MI'), 100, 'VALID');

-- Run by: USER1 - Verify tie-break rule returns 'Titanic' (MovieID 2 < MovieID 3, both tied at 3 tickets)
SELECT FN_MOST_WATCHED_MOVIE() AS tie_break_winner
FROM dual;

-- [SCREENSHOT PLACEHOLDER: FN_MOST_WATCHED_MOVIE() tie-break output -> 'Titanic']

-- Run by: USER1 - Roll back temporary tie-break rows so seed data stays clean for Task 4
ROLLBACK;
