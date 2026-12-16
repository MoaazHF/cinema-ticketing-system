-- ==========================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- PARTS (I) AND (J): BLOCKING AND DEADLOCK
--
-- DO NOT RUN THIS FILE AS ONE SCRIPT.
-- Open 3 connections, turn auto-commit OFF in each one,
-- and run one step at a time in the session it names:
--   SESSION A = USER1
--   SESSION B = USER2
--   SESSION C = MANAGER_USER
-- Each UPDATE must report 1 row updated.
-- ==========================================


-- ==========================================
-- PART (I): BLOCKING DEMONSTRATION
-- ==========================================

-- STEP I1 | SESSION A (USER1)
-- Lock the ticket row. Do NOT commit.
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = (SELECT MIN(TicketID) FROM USER1.TICKETS);

-- STEP I2 | SESSION B (USER2)
-- Update the same row. This statement waits.
UPDATE USER1.TICKETS
SET Status = 'VALID'
WHERE TicketID = (SELECT MIN(TicketID) FROM USER1.TICKETS);

-- STEP I3 | SESSION C (MANAGER_USER)
-- While SESSION B waits, show the blocker and the waiting session
SELECT
    CASE
        WHEN BLOCKING_SESSION IS NOT NULL THEN 'WAITING'
        ELSE 'BLOCKER'
    END AS SessionRole,
    USERNAME,
    SID,
    SERIAL#,
    EVENT,
    BLOCKING_SESSION
FROM V$SESSION
WHERE BLOCKING_SESSION IS NOT NULL
   OR SID IN (SELECT BLOCKING_SESSION FROM V$SESSION)
ORDER BY SessionRole;

-- STEP I4 | SESSION A (USER1)
-- Release the row. SESSION B now completes its update.
COMMIT;

-- STEP I5 | SESSION B (USER2)
-- Save the update, which restores the original status
COMMIT;


-- ==========================================
-- PART (J): DEADLOCK DEMONSTRATION
-- Row A = first ticket, Row R = movie 2
-- ==========================================

-- STEP J1 | SESSION A (USER1)
-- Lock row A. Do NOT commit.
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = (SELECT MIN(TicketID) FROM USER1.TICKETS);

-- STEP J2 | SESSION B (USER2)
-- Lock row R. Do NOT commit.
UPDATE USER1.MOVIES
SET TicketPrice = 125
WHERE MovieID = 2;

-- STEP J3 | SESSION A (USER1)
-- Request row R, locked by SESSION B. This statement waits.
UPDATE USER1.MOVIES
SET TicketPrice = 130
WHERE MovieID = 2;

-- STEP J4 | SESSION B (USER2)
-- Request row A, locked by SESSION A. This closes the circle.
-- Within a few seconds, ONE of the two sessions gets ORA-00060.
UPDATE USER1.TICKETS
SET Status = 'USED'
WHERE TicketID = (SELECT MIN(TicketID) FROM USER1.TICKETS);

-- STEP J5 | SESSION A AND B (BOTH USERS)
-- Run first in the session that got ORA-00060, then in the other one.
-- Oracle cancelled only the failed statement, so both must roll back.
ROLLBACK;

-- STEP J6 | SESSION A (USER1)
-- Confirm nothing changed: ticket is VALID, movie 2 costs 120
SELECT TicketID, Status
FROM USER1.TICKETS
WHERE TicketID = (SELECT MIN(TicketID) FROM USER1.TICKETS);

SELECT MovieID, TicketPrice
FROM USER1.MOVIES
WHERE MovieID = 2;
