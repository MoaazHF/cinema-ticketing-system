-- ==========================================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- FILE 3 OF 7 | RUN AS: USER1 (OBJECT OWNER) | RUN ONCE
-- ==========================================================

-- ==========================================================
-- PART (A): SYSTEM PRIVILEGE FOR USER2
-- ==========================================================

-- Uses the ADMIN OPTION received from the Manager
GRANT CREATE SESSION TO USER2;

-- ==========================================================
-- PART (B): SEQUENCES, TABLES AND CONSTRAINTS
-- ==========================================================

CREATE SEQUENCE MOVIES_SEQ;
CREATE SEQUENCE CUSTOMERS_SEQ;
CREATE SEQUENCE TICKETS_SEQ;
CREATE SEQUENCE TICKETS_LOG_SEQ;

CREATE TABLE MOVIES (
    MovieID      NUMBER        CONSTRAINT pk_movies PRIMARY KEY,
    Title        VARCHAR2(100) NOT NULL,
    Genre        VARCHAR2(50)  NOT NULL,
    TicketPrice  NUMBER(10,2)  NOT NULL
        CONSTRAINT ck_movies_price CHECK (TicketPrice > 0),
    ShowCapacity NUMBER        NOT NULL
        CONSTRAINT ck_movies_capacity CHECK (ShowCapacity > 0)
);

CREATE TABLE CUSTOMERS (
    CustomerID NUMBER        CONSTRAINT pk_customers PRIMARY KEY,
    Name       VARCHAR2(100) NOT NULL,
    Phone      VARCHAR2(20)  NOT NULL
        CONSTRAINT uq_customers_phone UNIQUE
);

-- Transaction table: one row = one ticket
CREATE TABLE TICKETS (
    TicketID   NUMBER       CONSTRAINT pk_tickets PRIMARY KEY,
    MovieID    NUMBER       NOT NULL
        CONSTRAINT fk_tickets_movie REFERENCES MOVIES (MovieID),
    CustomerID NUMBER       NOT NULL
        CONSTRAINT fk_tickets_customer REFERENCES CUSTOMERS (CustomerID),
    ShowDate   DATE         NOT NULL,
    Price      NUMBER(10,2) NOT NULL
        CONSTRAINT ck_tickets_price CHECK (Price > 0),
    Status     VARCHAR2(20) DEFAULT 'VALID' NOT NULL
        CONSTRAINT ck_tickets_status CHECK (Status IN ('VALID', 'USED', 'CANCELLED'))
);

-- Filled only by the trigger in part (K)
CREATE TABLE TICKETS_LOG (
    LogID      NUMBER       CONSTRAINT pk_tickets_log PRIMARY KEY,
    TicketID   NUMBER       NOT NULL,
    ActionType VARCHAR2(20) NOT NULL
        CONSTRAINT ck_tickets_log_action CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP    DEFAULT SYSTIMESTAMP NOT NULL
);

-- ==========================================================
-- PART (K): TRIGGER
-- Created before any ticket exists, so every ticket is logged
-- ==========================================================

-- ActionTime is filled by its default value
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
    VALUES (TICKETS_LOG_SEQ.NEXTVAL, :NEW.TicketID, v_action);
END;
/

-- ==========================================================
-- PART (B): REFERENCE DATA
-- ==========================================================

-- Inception has only 2 seats, to test the sold-out rule
INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (MOVIES_SEQ.NEXTVAL, 'Inception', 'Sci-Fi', 150, 2);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (MOVIES_SEQ.NEXTVAL, 'Titanic', 'Romance', 120, 100);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (MOVIES_SEQ.NEXTVAL, 'The Conjuring', 'Horror', 100, 80);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (MOVIES_SEQ.NEXTVAL, 'Interstellar', 'Sci-Fi', 180, 120);

INSERT INTO MOVIES (MovieID, Title, Genre, TicketPrice, ShowCapacity)
VALUES (MOVIES_SEQ.NEXTVAL, 'Joker', 'Drama', 130, 90);

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Ahmed Mohamed', '01012345678');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Mona Ali', '01023456789');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Omar Hassan', '01034567890');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Sara Mahmoud', '01045678901');

INSERT INTO CUSTOMERS (CustomerID, Name, Phone)
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Youssef Adel', '01056789012');

COMMIT;

-- ==========================================================
-- PART (D): FUNCTIONS
-- Cancelled tickets are ignored
-- ==========================================================

-- 1. Average ticket price for a genre (0 if there are no tickets)
CREATE OR REPLACE FUNCTION FN_AVG_TICKET_PRICE (
    p_genre IN MOVIES.Genre%TYPE
)
RETURN NUMBER
IS
    v_avg_price NUMBER;
BEGIN
    SELECT NVL(AVG(t.Price), 0)
    INTO v_avg_price
    FROM TICKETS t
    JOIN MOVIES m ON m.MovieID = t.MovieID
    WHERE UPPER(m.Genre) = UPPER(p_genre)
      AND t.Status <> 'CANCELLED';

    RETURN v_avg_price;
END;
/

-- 2. Total spending of a customer (0 if there are no tickets)
CREATE OR REPLACE FUNCTION FN_TOTAL_CUSTOMER_SPENDING (
    p_customer_id IN CUSTOMERS.CustomerID%TYPE
)
RETURN NUMBER
IS
    v_total_spending NUMBER;
BEGIN
    SELECT NVL(SUM(Price), 0)
    INTO v_total_spending
    FROM TICKETS
    WHERE CustomerID = p_customer_id
      AND Status <> 'CANCELLED';

    RETURN v_total_spending;
END;
/

-- 3. Title of the movie with the most tickets (NULL if there are no tickets)
--    Ties are broken by the smallest MovieID
CREATE OR REPLACE FUNCTION FN_MOST_WATCHED_MOVIE
RETURN VARCHAR2
IS
    v_title MOVIES.Title%TYPE;
BEGIN
    SELECT m.Title
    INTO v_title
    FROM TICKETS t
    JOIN MOVIES m ON m.MovieID = t.MovieID
    WHERE t.Status <> 'CANCELLED'
    GROUP BY m.MovieID, m.Title
    ORDER BY COUNT(*) DESC, m.MovieID
    FETCH FIRST 1 ROW ONLY;

    RETURN v_title;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

-- ==========================================================
-- PART (E): STORED PROCEDURE
-- -20001 = sold out, -20002 = unknown movie, -20003 = unknown customer
-- It does not COMMIT: the calling block does
-- ==========================================================

CREATE OR REPLACE PROCEDURE SELL_TICKET (
    p_movie_id    IN MOVIES.MovieID%TYPE,
    p_customer_id IN CUSTOMERS.CustomerID%TYPE,
    p_show_date   IN DATE
)
IS
    v_capacity       MOVIES.ShowCapacity%TYPE;
    v_price          MOVIES.TicketPrice%TYPE;
    v_customer_count NUMBER;
    v_sold_count     NUMBER;
BEGIN
    -- Rule 1: the movie must exist
    -- FOR UPDATE locks the movie row, so two sessions cannot sell the last seat
    BEGIN
        SELECT ShowCapacity, TicketPrice
        INTO v_capacity, v_price
        FROM MOVIES
        WHERE MovieID = p_movie_id
        FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Movie does not exist');
    END;

    -- Rule 2: the customer must exist
    SELECT COUNT(*)
    INTO v_customer_count
    FROM CUSTOMERS
    WHERE CustomerID = p_customer_id;

    IF v_customer_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Customer does not exist');
    END IF;

    -- Rule 3: the show must have a free seat
    SELECT COUNT(*)
    INTO v_sold_count
    FROM TICKETS
    WHERE MovieID = p_movie_id
      AND ShowDate = p_show_date
      AND Status <> 'CANCELLED';

    IF v_sold_count >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 'Show is sold out');
    END IF;

    INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
    VALUES (TICKETS_SEQ.NEXTVAL, p_movie_id, p_customer_id, p_show_date, v_price, 'VALID');
END;
/

-- ==========================================================
-- PART (H): VIEWS
-- ==========================================================

-- 1. Every ticket with its customer and movie
CREATE OR REPLACE VIEW V_TICKETS_DETAILS AS
SELECT
    t.TicketID,
    c.Name  AS CustomerName,
    m.Title AS MovieTitle,
    m.Genre,
    t.ShowDate,
    t.Price,
    t.Status
FROM TICKETS t
JOIN CUSTOMERS c ON c.CustomerID = t.CustomerID
JOIN MOVIES m    ON m.MovieID = t.MovieID;

-- 2. Number of tickets and total price per genre (cancelled tickets ignored)
CREATE OR REPLACE VIEW V_TICKETS_SUMMARY AS
SELECT
    m.Genre,
    COUNT(t.TicketID)    AS TotalTickets,
    NVL(SUM(t.Price), 0) AS TotalRevenue
FROM MOVIES m
LEFT JOIN TICKETS t
    ON t.MovieID = m.MovieID
   AND t.Status <> 'CANCELLED'
GROUP BY m.Genre;

-- ==========================================================
-- PART (A): OBJECT PRIVILEGES FOR USER2
-- ==========================================================

-- GRANT OPTION: USER2 can pass SELECT on MOVIES on to other users
GRANT SELECT ON MOVIES TO USER2 WITH GRANT OPTION;
GRANT UPDATE ON MOVIES TO USER2;

GRANT SELECT ON CUSTOMERS TO USER2;
GRANT SELECT, INSERT, UPDATE ON TICKETS TO USER2;
GRANT SELECT ON TICKETS_LOG TO USER2;
GRANT SELECT ON TICKETS_SEQ TO USER2;
GRANT EXECUTE ON SELL_TICKET TO USER2;
