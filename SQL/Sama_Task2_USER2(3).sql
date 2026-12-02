/* ==========================================
   Cinema Ticketing System
   Member: Sama
   Part: Task 2 - USER2

   Instructions:
   1. Connect using USER2_CONNECTION.
   2. USER1 must create the tables and grant
      the required privileges first.
   3. Run the statements in order.
   ========================================== */

-- USER2: View Movies
SELECT * FROM USER1.MOVIES;

-- USER2: View Customers
SELECT * FROM USER1.CUSTOMERS;

-- USER2: Insert First Ticket
INSERT INTO USER1.TICKETS
    (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (
    1,
    (SELECT MovieID FROM USER1.MOVIES WHERE Title = 'Inception'),
    (SELECT CustomerID FROM USER1.CUSTOMERS WHERE Name = 'Ahmed Mohamed'),
    TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE Title = 'Inception'),
    'VALID'
);

COMMIT;

-- USER2: Insert Second Ticket
INSERT INTO USER1.TICKETS
    (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (
    2,
    (SELECT MovieID FROM USER1.MOVIES WHERE Title = 'Inception'),
    (SELECT CustomerID FROM USER1.CUSTOMERS WHERE Name = 'Mona Ali'),
    TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE Title = 'Inception'),
    'USED'
);

COMMIT;

-- USER2: Insert Third Ticket
INSERT INTO USER1.TICKETS
    (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (
    3,
    (SELECT MovieID FROM USER1.MOVIES WHERE Title = 'Titanic'),
    (SELECT CustomerID FROM USER1.CUSTOMERS WHERE Name = 'Omar Hassan'),
    TO_DATE('2026-12-05 19:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE Title = 'Titanic'),
    'VALID'
);

COMMIT;

-- USER2: Insert Fourth Ticket
INSERT INTO USER1.TICKETS
    (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (
    4,
    (SELECT MovieID FROM USER1.MOVIES WHERE Title = 'The Conjuring'),
    (SELECT CustomerID FROM USER1.CUSTOMERS WHERE Name = 'Sara Mahmoud'),
    TO_DATE('2026-12-06 20:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE Title = 'The Conjuring'),
    'USED'
);

COMMIT;

-- USER2: Insert Fifth Ticket
INSERT INTO USER1.TICKETS
    (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
VALUES (
    5,
    (SELECT MovieID FROM USER1.MOVIES WHERE Title = 'Interstellar'),
    (SELECT CustomerID FROM USER1.CUSTOMERS WHERE Name = 'Youssef Adel'),
    TO_DATE('2026-12-06 18:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT TicketPrice FROM USER1.MOVIES WHERE Title = 'Interstellar'),
    'CANCELLED'
);

COMMIT;

-- USER2: Verify Inserted Tickets
SELECT
    t.TicketID,
    c.Name AS CustomerName,
    m.Title AS MovieTitle,
    t.ShowDate,
    t.Price,
    t.Status
FROM USER1.TICKETS t
JOIN USER1.CUSTOMERS c
    ON t.CustomerID = c.CustomerID
JOIN USER1.MOVIES m
    ON t.MovieID = m.MovieID
ORDER BY t.TicketID;

-- USER2: Grant SELECT on MOVIES to MANAGER_USER
GRANT SELECT ON USER1.MOVIES TO MANAGER_USER;

-- USER2: Verify Manager Privileges
SELECT GRANTEE, TABLE_SCHEMA, TABLE_NAME, PRIVILEGE
FROM ALL_TAB_PRIVS
WHERE GRANTEE = 'MANAGER_USER'
AND TABLE_SCHEMA = 'USER1'
AND TABLE_NAME = 'MOVIES';
