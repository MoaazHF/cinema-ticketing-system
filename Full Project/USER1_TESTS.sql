-- ==========================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- TESTS AND OUTPUT FOR PARTS (D), (F), (G), (H)
-- EXECUTED BY: USER1, AFTER USER2.sql
-- ==========================================

-- ==========================================
-- PART (D): FUNCTION TESTING
-- ==========================================

-- Cancelled Interstellar ticket is ignored: expected 150
SELECT FN_AVG_TICKET_PRICE('Sci-Fi') AS AvgSciFi
FROM DUAL;

-- Expected 120
SELECT FN_AVG_TICKET_PRICE('Romance') AS AvgRomance
FROM DUAL;

-- Genre with no tickets: expected 0
SELECT FN_AVG_TICKET_PRICE('Comedy') AS AvgComedy
FROM DUAL;

-- Inception 150 + Joker 130: expected 280
SELECT FN_TOTAL_CUSTOMER_SPENDING(1) AS Customer1Spending
FROM DUAL;

-- Only ticket is cancelled: expected 0
SELECT FN_TOTAL_CUSTOMER_SPENDING(5) AS Customer5Spending
FROM DUAL;

-- Customer does not exist: expected 0
SELECT FN_TOTAL_CUSTOMER_SPENDING(999) AS UnknownCustomerSpending
FROM DUAL;

-- Expected Inception
SELECT FN_MOST_WATCHED_MOVIE AS MostWatchedMovie
FROM DUAL;

-- Tie-break: Titanic (MovieID 2) and The Conjuring (MovieID 3) both reach 3 tickets
-- Temporary rows, removed by the ROLLBACK below
INSERT INTO TICKETS
VALUES (9001, 2, 1, TO_DATE('2026-12-10 18:00', 'YYYY-MM-DD HH24:MI'), 120, 'VALID');

INSERT INTO TICKETS
VALUES (9002, 2, 2, TO_DATE('2026-12-10 18:00', 'YYYY-MM-DD HH24:MI'), 120, 'VALID');

INSERT INTO TICKETS
VALUES (9003, 3, 1, TO_DATE('2026-12-10 20:00', 'YYYY-MM-DD HH24:MI'), 100, 'VALID');

INSERT INTO TICKETS
VALUES (9004, 3, 2, TO_DATE('2026-12-10 20:00', 'YYYY-MM-DD HH24:MI'), 100, 'VALID');

-- Smallest MovieID wins: expected Titanic
SELECT FN_MOST_WATCHED_MOVIE AS TieBreakWinner
FROM DUAL;

ROLLBACK;


-- ==========================================
-- PART (F): TICKET REPORT
-- EXECUTED BY: USER1
-- ==========================================

SET SERVEROUTPUT ON;

DECLARE
    v_status VARCHAR2(20);
BEGIN
    FOR rec IN (
        SELECT
            c.Name AS CustomerName,
            m.Title AS MovieTitle,
            m.Genre,
            t.ShowDate,
            t.Price,
            t.Status
        FROM TICKETS t
        JOIN CUSTOMERS c
            ON t.CustomerID = c.CustomerID
        JOIN MOVIES m
            ON t.MovieID = m.MovieID
        ORDER BY t.TicketID
    )
    LOOP
        IF rec.Status = 'VALID' THEN
            v_status := 'Upcoming';

        ELSIF rec.Status = 'USED' THEN
            v_status := 'Watched';

        ELSIF rec.Status = 'CANCELLED' THEN
            v_status := 'Cancelled';

        ELSE
            v_status := 'Unknown';
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Customer: ' || rec.CustomerName ||
            ' | Movie: ' || rec.MovieTitle ||
            ' | Genre: ' || rec.Genre ||
            ' | Date: ' || TO_CHAR(rec.ShowDate, 'DD-MON-YYYY HH24:MI') ||
            ' | Price: ' || rec.Price ||
            ' | Status: ' || v_status
        );
    END LOOP;
END;
/


-- ==========================================
-- PART (G): SHOW STATISTICS
-- EXECUTED BY: USER1
-- ==========================================

SELECT
    m.MovieID,
    m.Title,
    t.ShowDate,
    COUNT(
        CASE
            WHEN t.Status <> 'CANCELLED'
            THEN t.TicketID
        END
    ) AS TicketsSold,
    m.ShowCapacity -
    COUNT(
        CASE
            WHEN t.Status <> 'CANCELLED'
            THEN t.TicketID
        END
    ) AS SeatsRemaining,
    NVL(
        SUM(
            CASE
                WHEN t.Status <> 'CANCELLED'
                THEN t.Price
                ELSE 0
            END
        ), 0
    ) AS Revenue
FROM MOVIES m
LEFT JOIN TICKETS t
    ON m.MovieID = t.MovieID
GROUP BY
    m.MovieID,
    m.Title,
    m.ShowCapacity,
    t.ShowDate
ORDER BY
    m.MovieID,
    t.ShowDate;


-- ==========================================
-- PART (H): VIEW OUTPUT
-- ==========================================

-- Test Ticket Details View
SELECT * FROM V_TICKETS_DETAILS;

-- Test Ticket Summary View
SELECT * FROM V_TICKETS_SUMMARY;
