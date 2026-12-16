-- ==========================================
-- PART (A): TEST SELECT PRIVILEGES
-- EXECUTED BY: USER2
-- ==========================================

-- View Movies
SELECT * FROM USER1.MOVIES;

-- View Customers
SELECT * FROM USER1.CUSTOMERS;

-- Use the GRANT OPTION received from USER1
GRANT SELECT ON USER1.MOVIES TO MANAGER_USER;

-- ==========================================
-- PART (A): INSERT TICKETS
-- EXECUTED BY: USER2
-- ==========================================

-- Tickets 1 and 2 fill both seats of this Inception show
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    1,
    1,
    TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 1),
    'VALID'
);

-- Second Inception seat
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    1,
    2,
    TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 1),
    'USED'
);

-- Titanic
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    2,
    3,
    TO_DATE('2026-12-05 19:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 2),
    'VALID'
);

-- The Conjuring
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    3,
    4,
    TO_DATE('2026-12-06 20:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 3),
    'USED'
);

-- Interstellar, cancelled
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    4,
    5,
    TO_DATE('2026-12-06 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 4),
    'CANCELLED'
);

COMMIT;

-- View Tickets
SELECT * FROM USER1.TICKETS;

-- ==========================================
-- PART (E): STORED PROCEDURE TESTING
-- EXECUTED BY: USER2
-- ==========================================

-- Successful Ticket Sale
BEGIN
    USER1.SELL_TICKET(
        5,
        1,
        TO_DATE('2026-12-07 18:00', 'YYYY-MM-DD HH24:MI')
    );
    COMMIT;
END;
/

-- Test Sold Out Movie: expected ORA-20001
BEGIN
    USER1.SELL_TICKET(
        1,
        3,
        TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI')
    );
END;
/

-- Test Non-Existing Movie: expected ORA-20002
BEGIN
    USER1.SELL_TICKET(
        999,
        1,
        SYSDATE
    );
END;
/

-- Test Non-Existing Customer: expected ORA-20003
BEGIN
    USER1.SELL_TICKET(
        5,
        999,
        SYSDATE
    );
END;
/

-- ==========================================
-- PART (K): TRIGGER & LOG TABLE TESTING
-- EXECUTED BY: USER2
-- ==========================================

-- New INSERT, logged by the trigger
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    5,
    2,
    TO_DATE('2026-12-20 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE MovieID = 5),
    'VALID'
);

-- UPDATE, logged by the trigger
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE MovieID = 2
  AND CustomerID = 3;

COMMIT;

-- Check Logged INSERT and UPDATE Operations
SELECT
    LogID,
    TicketID,
    ActionType,
    ActionTime
FROM USER1.TICKETS_LOG
ORDER BY LogID;

-- ==========================================
-- PART (I): BLOCKING DEMONSTRATION
-- EXECUTED BY: USER1, USER2 & MANAGER_USER
-- ==========================================

-- USER1: Lock the Ticket Row
-- Execute without COMMIT from USER1_CONNECTION

UPDATE USER1.TICKETS
SET Status = 'VALID'
WHERE TicketID = 27;

-- USER2: Update the Locked Ticket
-- This statement waits until USER1 commits the transaction

UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = 27;

COMMIT;

-- ==========================================
-- PART (J): DEADLOCK DEMONSTRATION
-- EXECUTED BY: USER1 & USER2
-- ==========================================

-- USER1: Lock the Ticket Row
-- Execute without COMMIT
UPDATE USER1.TICKETS
SET Status = 'VALID'
WHERE TicketID = 27;

-- USER2: Lock a Movie Row
-- Execute without COMMIT
UPDATE USER1.MOVIES
SET TicketPrice = 125
WHERE MovieID = 2;

-- USER1: Request the Movie Row Locked by USER2
UPDATE USER1.MOVIES
SET TicketPrice = 130
WHERE MovieID = 2;

-- USER2: Request the Ticket Row Locked by USER1
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = 27;

-- After ORA-00060 Deadlock Error

-- USER1: Rollback Transaction
ROLLBACK;

-- USER2: Rollback Transaction
ROLLBACK;

SELECT
    TicketID,
    MovieID,
    CustomerID,
    ShowDate,
    Price,
    Status
FROM USER1.TICKETS
ORDER BY TicketID;

SELECT * FROM USER1.MOVIES;

SELECT *
FROM USER1.TICKETS
ORDER BY TicketID;
