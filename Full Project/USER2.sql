-- ==========================================
-- PART (A): TEST SELECT PRIVILEGES
-- EXECUTED BY: USER2
-- ==========================================

-- View Movies
SELECT * FROM USER1.MOVIES;

-- View Customers
SELECT * FROM USER1.CUSTOMERS;

-- View Tickets
SELECT * FROM USER1.TICKETS;

-- View Tickets Log
SELECT * FROM USER1.TICKETS_LOG;

-- ==========================================
-- PART (A): TEST INSERT & UPDATE PRIVILEGES
-- EXECUTED BY: USER2
-- ==========================================

-- Insert a New Ticket
INSERT INTO USER1.TICKETS (
    TicketID, MovieID, CustomerID, ShowDate, Price, Status
)
VALUES (
    USER1.TICKETS_SEQ.NEXTVAL,
    5,
    1,
    TO_DATE('2026-12-08 18:00', 'YYYY-MM-DD HH24:MI'),
    130,
    'VALID'
);
INSERT INTO USER1.TICKETS
VALUES (USER1.TICKETS_SEQ.NEXTVAL, 5, 1,
        TO_DATE('25-DEC-2026 18:00','DD-MON-YYYY HH24:MI'),
        130, 'VALID');

INSERT INTO USER1.TICKETS
VALUES (USER1.TICKETS_SEQ.NEXTVAL, 5, 2,
        TO_DATE('26-DEC-2026 18:00','DD-MON-YYYY HH24:MI'),
        130, 'VALID');

INSERT INTO USER1.TICKETS
VALUES (USER1.TICKETS_SEQ.NEXTVAL, 5, 3,
        TO_DATE('27-DEC-2026 18:00','DD-MON-YYYY HH24:MI'),
        130, 'VALID');

INSERT INTO USER1.TICKETS
VALUES (USER1.TICKETS_SEQ.NEXTVAL, 5, 4,
        TO_DATE('28-DEC-2026 18:00','DD-MON-YYYY HH24:MI'),
        130, 'VALID');

INSERT INTO USER1.TICKETS
VALUES (USER1.TICKETS_SEQ.NEXTVAL, 5, 5,
        TO_DATE('29-DEC-2026 18:00','DD-MON-YYYY HH24:MI'),
        130, 'VALID');
        
        COMMIT;

-- Update Ticket Status
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = 27;

COMMIT;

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
END;
/
COMMIT;

-- Test Sold Out Movie
BEGIN
    USER1.SELL_TICKET(
        1,
        3,
        TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI')
    );
END;
/


-- Test Non-Existing Movie
BEGIN
    USER1.SELL_TICKET(
        999,
        1,
        SYSDATE
    );
END;
/

-- Test Non-Existing Customer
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
