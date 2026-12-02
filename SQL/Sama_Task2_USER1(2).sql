/* ==========================================
   Cinema Ticketing System
   Member: Sama
   Part: Task 2 - USER1

   Instructions:
   1. Connect using USER1_CONNECTION.
   2. Run the statements in the given order.
   3. Execute each section separately.
   4. Take screenshots of the execution results.
   ========================================== */

-- USER1: Create Movies Sequence
CREATE SEQUENCE movies_seq
START WITH 1
INCREMENT BY 1;

-- USER1: Create Customers Sequence
CREATE SEQUENCE customers_seq
START WITH 1
INCREMENT BY 1;

-- USER1: Create Tickets Sequence
CREATE SEQUENCE tickets_seq
START WITH 6
INCREMENT BY 1;

-- USER1: Create Tickets Log Sequence
CREATE SEQUENCE tickets_log_seq
START WITH 1
INCREMENT BY 1;

-- USER1: Create Movies Table
CREATE TABLE MOVIES (
    MovieID NUMBER PRIMARY KEY,
    Title VARCHAR2(100) NOT NULL,
    Genre VARCHAR2(50) NOT NULL,
    TicketPrice NUMBER(10,2) CHECK (TicketPrice > 0),
    ShowCapacity NUMBER CHECK (ShowCapacity > 0)
);

-- USER1: Create Customers Table
CREATE TABLE CUSTOMERS (
    CustomerID NUMBER PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    Phone VARCHAR2(20) NOT NULL UNIQUE
);

-- USER1: Create Tickets Table
CREATE TABLE TICKETS (
    TicketID NUMBER PRIMARY KEY,
    MovieID NUMBER NOT NULL,
    CustomerID NUMBER NOT NULL,
    ShowDate DATE NOT NULL,
    Price NUMBER(10,2) NOT NULL,
    Status VARCHAR2(20) DEFAULT 'VALID'
        CHECK (Status IN ('VALID', 'USED', 'CANCELLED')),

    CONSTRAINT fk_ticket_movie
        FOREIGN KEY (MovieID) REFERENCES MOVIES(MovieID),

    CONSTRAINT fk_ticket_customer
        FOREIGN KEY (CustomerID) REFERENCES CUSTOMERS(CustomerID),

    CONSTRAINT chk_ticket_price
        CHECK (Price > 0)
);

-- USER1: Make Ticket Status Required
ALTER TABLE TICKETS
MODIFY (Status NOT NULL);

-- USER1: Create Tickets Log Table
CREATE TABLE TICKETS_LOG (
    LogID NUMBER PRIMARY KEY,
    TicketID NUMBER NOT NULL,
    ActionType VARCHAR2(20) NOT NULL
        CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP
);


-- USER1: Grant SELECT on CUSTOMERS to USER2
GRANT SELECT ON CUSTOMERS TO USER2;

-- USER1: Grant SELECT on TICKETS to USER2
GRANT SELECT ON TICKETS TO USER2;

-- USER1: Grant SELECT on TICKETS_LOG to USER2
GRANT SELECT ON TICKETS_LOG TO USER2;

-- USER1: Grant INSERT on TICKETS to USER2
GRANT INSERT ON TICKETS TO USER2;

-- USER1: Grant UPDATE on TICKETS to USER2
GRANT UPDATE ON TICKETS TO USER2;

-- USER1: Grant UPDATE on MOVIES to USER2
GRANT UPDATE ON MOVIES TO USER2;

-- USER1: Grant SELECT on MOVIES with Grant Option
GRANT SELECT ON MOVIES TO USER2 WITH GRANT OPTION;

-- USER1: Make Movie Price and Capacity Required
ALTER TABLE MOVIES
MODIFY (
    TicketPrice NOT NULL,
    ShowCapacity NOT NULL
);

-- USER1: Insert Movies
INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (movies_seq.NEXTVAL, 'Inception', 'Sci-Fi', 150, 2);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (movies_seq.NEXTVAL, 'Titanic', 'Romance', 120, 100);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (movies_seq.NEXTVAL, 'The Conjuring', 'Horror', 100, 80);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (movies_seq.NEXTVAL, 'Interstellar', 'Sci-Fi', 180, 120);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (movies_seq.NEXTVAL, 'Joker', 'Drama', 130, 90);

COMMIT;


-- USER1: Insert Customers
INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (customers_seq.NEXTVAL, 'Ahmed Mohamed', '01012345678');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (customers_seq.NEXTVAL, 'Mona Ali', '01023456789');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (customers_seq.NEXTVAL, 'Omar Hassan', '01034567890');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (customers_seq.NEXTVAL, 'Sara Mahmoud', '01045678901');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (customers_seq.NEXTVAL, 'Youssef Adel', '01056789012');

COMMIT;

-- USER1: Verify Movies
SELECT MovieID, Title, Genre, TicketPrice, ShowCapacity
FROM MOVIES
ORDER BY MovieID;

-- USER1: Verify Customers
SELECT CustomerID, Name, Phone
FROM CUSTOMERS
ORDER BY CustomerID;