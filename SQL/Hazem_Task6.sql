/* ==========================================
   Cinema Ticketing System
   Member: Hazem
   Part: Task 6 - (h) Views and (k) Trigger

   Run after Task 1 (Mariam) and Task 2 (Sama).
   Service name: FREEPDB1
   ========================================== */

-- Display settings for SQL*Plus
SET LINESIZE 200
SET PAGESIZE 100
COLUMN CustomerName FORMAT A20
COLUMN MovieTitle FORMAT A20
COLUMN Genre FORMAT A10
COLUMN ActionType FORMAT A10
COLUMN ActionTime FORMAT A30


-- ==========================================
-- Connect as USER1
-- ==========================================

-- USER1: view of tickets with customer name, movie title and genre
CREATE OR REPLACE VIEW V_TICKETS_DETAILS AS
SELECT t.TicketID,
       c.Name  AS CustomerName,
       m.Title AS MovieTitle,
       m.Genre,
       t.ShowDate,
       t.Price,
       t.Status
FROM TICKETS t
JOIN CUSTOMERS c ON t.CustomerID = c.CustomerID
JOIN MOVIES m ON t.MovieID = m.MovieID;

-- USER1: show the details view
SELECT * FROM V_TICKETS_DETAILS ORDER BY TicketID;

-- USER1: view of ticket count and total price per genre (CANCELLED excluded)
CREATE OR REPLACE VIEW V_TICKETS_SUMMARY AS
SELECT m.Genre,
       COUNT(*)     AS TicketsCount,
       SUM(t.Price) AS TotalPrice
FROM TICKETS t
JOIN MOVIES m ON t.MovieID = m.MovieID
WHERE t.Status <> 'CANCELLED'
GROUP BY m.Genre;

-- USER1: show the summary view
SELECT * FROM V_TICKETS_SUMMARY;

-- USER1: log every insert and update on TICKETS
CREATE OR REPLACE TRIGGER TRG_TICKETS_LOG
AFTER INSERT OR UPDATE ON TICKETS
FOR EACH ROW
DECLARE
    v_action TICKETS_LOG.ActionType%TYPE;
BEGIN
    IF INSERTING THEN
        v_action := 'INSERT';
    ELSIF UPDATING THEN
        v_action := 'UPDATE';
    END IF;
    INSERT INTO TICKETS_LOG (LogID, TicketID, ActionType)
    VALUES (tickets_log_seq.NEXTVAL, :NEW.TicketID, v_action);
END;
/

-- USER1: allow USER2 to get new ticket IDs from the sequence
GRANT SELECT ON tickets_seq TO USER2;


-- ==========================================
-- Connect as USER2
-- ==========================================

-- USER2: insert one ticket (fires the trigger)
INSERT INTO USER1.TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
SELECT USER1.tickets_seq.NEXTVAL, MovieID, 2,
       TO_DATE('2026-12-20 20:00', 'YYYY-MM-DD HH24:MI'),
       TicketPrice, 'VALID'
FROM USER1.MOVIES
WHERE Title = 'Titanic';

-- USER2: update one ticket (fires the trigger)
UPDATE USER1.TICKETS SET Status = 'USED' WHERE TicketID = 3;

-- USER2: save the changes
COMMIT;

-- USER2: show the log
SELECT * FROM USER1.TICKETS_LOG ORDER BY LogID;
