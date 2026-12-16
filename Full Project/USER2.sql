-- ==========================================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- FILE 4 OF 7 | RUN AS: USER2 (DATA ENTRY) | RUN ONCE
-- ==========================================================

-- ==========================================================
-- PART (A): USE THE OBJECT PRIVILEGES
-- ==========================================================

-- SELECT privilege
SELECT * FROM USER1.MOVIES;
SELECT * FROM USER1.CUSTOMERS;

-- GRANT OPTION received from USER1
GRANT SELECT ON USER1.MOVIES TO MANAGER_USER;

-- ==========================================================
-- PART (A): INSERT 5 TICKETS
-- Price is copied from the movie
-- ==========================================================

-- Ticket 1: first of the 2 Inception seats
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 1,
       TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'VALID'
FROM USER1.MOVIES
WHERE Title = 'Inception';

-- Ticket 2: second seat, so this show is now full
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 2,
       TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'USED'
FROM USER1.MOVIES
WHERE Title = 'Inception';

-- Ticket 3
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 3,
       TO_DATE('2026-12-05 19:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'VALID'
FROM USER1.MOVIES
WHERE Title = 'Titanic';

-- Ticket 4
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 4,
       TO_DATE('2026-12-06 20:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'USED'
FROM USER1.MOVIES
WHERE Title = 'The Conjuring';

-- Ticket 5: cancelled, so the functions ignore it
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 5,
       TO_DATE('2026-12-06 18:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'CANCELLED'
FROM USER1.MOVIES
WHERE Title = 'Interstellar';

COMMIT;

SELECT * FROM USER1.TICKETS ORDER BY TicketID;

-- ==========================================================
-- PART (E): TEST THE STORED PROCEDURE
-- SELL_TICKET(movie, customer, show date)
-- ==========================================================

-- Success: Joker for customer 1
BEGIN
    USER1.SELL_TICKET(5, 1, TO_DATE('2026-12-07 18:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/

-- Expected error ORA-20001: the Inception show is full
BEGIN
    USER1.SELL_TICKET(1, 3, TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'));
END;
/

-- Expected error ORA-20002: movie 999 does not exist
BEGIN
    USER1.SELL_TICKET(999, 1, TO_DATE('2026-12-07 18:00', 'YYYY-MM-DD HH24:MI'));
END;
/

-- Expected error ORA-20003: customer 999 does not exist
BEGIN
    USER1.SELL_TICKET(5, 999, TO_DATE('2026-12-07 18:00', 'YYYY-MM-DD HH24:MI'));
END;
/

-- ==========================================================
-- PART (K): TEST THE TRIGGER
-- ==========================================================

-- New INSERT
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.TICKETS_SEQ.NEXTVAL, MovieID, 2,
       TO_DATE('2026-12-20 18:00', 'YYYY-MM-DD HH24:MI'), TicketPrice, 'VALID'
FROM USER1.MOVIES
WHERE Title = 'Joker';

-- UPDATE: Omar's Titanic ticket was used
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE MovieID = 2
  AND CustomerID = 3;

COMMIT;

-- Expected: 7 INSERT rows and 1 UPDATE row
SELECT LogID, TicketID, ActionType, ActionTime
FROM USER1.TICKETS_LOG
ORDER BY LogID;
