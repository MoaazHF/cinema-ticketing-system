
-- ==========================================
-- PART (A): USER2 SESSION PRIVILEGE
-- EXECUTED BY: USER1
-- ==========================================

-- Grant CREATE SESSION to USER2
GRANT CREATE SESSION TO USER2;


-- ==========================================
-- PART (B): SEQUENCES
-- ==========================================

-- Create Movies Sequence
CREATE SEQUENCE movies_seq START WITH 1 INCREMENT BY 1;

-- Create Customers Sequence
CREATE SEQUENCE customers_seq START WITH 1 INCREMENT BY 1;

-- Create Tickets Sequence
CREATE SEQUENCE tickets_seq START WITH 1 INCREMENT BY 1;

-- Create Tickets Log Sequence
CREATE SEQUENCE tickets_log_seq START WITH 1 INCREMENT BY 1;


-- ==========================================
-- PART (B): CREATE TABLES AND CONSTRAINTS
-- EXECUTED BY: USER1
-- ==========================================

-- Create Movies Table
CREATE TABLE MOVIES (
    MovieID NUMBER PRIMARY KEY,
    Title VARCHAR2(100) NOT NULL,
    Genre VARCHAR2(50) NOT NULL,
    TicketPrice NUMBER(10,2) NOT NULL
        CHECK (TicketPrice > 0),
    ShowCapacity NUMBER NOT NULL
        CHECK (ShowCapacity > 0)
);

-- Create Customers Table
CREATE TABLE CUSTOMERS (
    CustomerID NUMBER PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    Phone VARCHAR2(20) NOT NULL UNIQUE
);

-- Create Tickets Table
CREATE TABLE TICKETS (
    TicketID NUMBER PRIMARY KEY,
    MovieID NUMBER NOT NULL,
    CustomerID NUMBER NOT NULL,
    ShowDate DATE NOT NULL,
    Price NUMBER(10,2) NOT NULL
        CHECK (Price > 0),
    Status VARCHAR2(20) DEFAULT 'VALID' NOT NULL
        CHECK (Status IN ('VALID', 'USED', 'CANCELLED')),
    CONSTRAINT fk_ticket_movie
        FOREIGN KEY (MovieID) REFERENCES MOVIES(MovieID),
    CONSTRAINT fk_ticket_customer
        FOREIGN KEY (CustomerID) REFERENCES CUSTOMERS(CustomerID)
);

-- Create Tickets Log Table
CREATE TABLE TICKETS_LOG (
    LogID NUMBER PRIMARY KEY,
    TicketID NUMBER NOT NULL,
    ActionType VARCHAR2(20) NOT NULL
        CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- ==========================================
-- PART (K): TRIGGER & LOG TABLE
-- AFTER INSERT OR UPDATE
-- ==========================================
-- Trigger to Log Ticket Insert and Update Operations
CREATE OR REPLACE TRIGGER TRG_TICKETS_LOG
AFTER INSERT OR UPDATE ON TICKETS
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO TICKETS_LOG (
            LogID, TicketID, ActionType, ActionTime
        )
        VALUES (
            TICKETS_LOG_SEQ.NEXTVAL,
            :NEW.TicketID,
            'INSERT',
            SYSTIMESTAMP
        );

    ELSIF UPDATING THEN
        INSERT INTO TICKETS_LOG (
            LogID, TicketID, ActionType, ActionTime
        )
        VALUES (
            TICKETS_LOG_SEQ.NEXTVAL,
            :NEW.TicketID,
            'UPDATE',
            SYSTIMESTAMP
        );
    END IF;
END;
/


-- ==========================================
-- PART (B): INSERT SAMPLE DATA
-- EXECUTED BY: USER1
-- ==========================================

-- Insert Movies using Sequence
INSERT INTO MOVIES
VALUES (MOVIES_SEQ.NEXTVAL, 'Inception', 'Sci-Fi', 150, 2);

INSERT INTO MOVIES
VALUES (MOVIES_SEQ.NEXTVAL, 'Titanic', 'Romance', 120, 100);

INSERT INTO MOVIES
VALUES (MOVIES_SEQ.NEXTVAL, 'The Conjuring', 'Horror', 100, 80);

INSERT INTO MOVIES
VALUES (MOVIES_SEQ.NEXTVAL, 'Interstellar', 'Sci-Fi', 180, 120);

INSERT INTO MOVIES
VALUES (MOVIES_SEQ.NEXTVAL, 'Joker', 'Drama', 130, 90);


-- Insert Customers using Sequence
INSERT INTO CUSTOMERS
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Ahmed Mohamed', '01012345678');

INSERT INTO CUSTOMERS
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Mona Ali', '01023456789');

INSERT INTO CUSTOMERS
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Omar Hassan', '01034567890');

INSERT INTO CUSTOMERS
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Sara Mahmoud', '01045678901');

INSERT INTO CUSTOMERS
VALUES (CUSTOMERS_SEQ.NEXTVAL, 'Youssef Adel', '01056789012');

COMMIT;


-- ==========================================
-- PART (A): OBJECT PRIVILEGES
-- EXECUTED BY: USER1
-- ==========================================

-- Grant SELECT on MOVIES
GRANT SELECT ON MOVIES TO USER2;

-- Grant SELECT on CUSTOMERS
GRANT SELECT ON CUSTOMERS TO USER2;

-- Grant SELECT on TICKETS
GRANT SELECT ON TICKETS TO USER2;

-- Grant SELECT on TICKETS_LOG
GRANT SELECT ON TICKETS_LOG TO USER2;

-- Grant INSERT on TICKETS
GRANT INSERT ON TICKETS TO USER2;

-- Grant UPDATE on TICKETS
GRANT UPDATE ON TICKETS TO USER2;

-- Grant UPDATE on MOVIES
GRANT UPDATE ON MOVIES TO USER2;

-- Grant SELECT on MOVIES with GRANT OPTION
GRANT SELECT ON MOVIES TO USER2 WITH GRANT OPTION;

-- Grant SELECT on TICKETS_SEQ
GRANT SELECT ON TICKETS_SEQ TO USER2;


-- ==========================================
-- PART (D): FUNCTIONS
-- EXECUTED BY: USER1
-- ==========================================

-- Function 1: Calculate Average Ticket Price by Genre
CREATE OR REPLACE FUNCTION FN_AVG_TICKET_PRICE (
    p_genre IN VARCHAR2
)
RETURN NUMBER
IS
    v_avg_price NUMBER;
BEGIN
    SELECT NVL(AVG(t.Price), 0)
    INTO v_avg_price
    FROM TICKETS t
    JOIN MOVIES m
        ON t.MovieID = m.MovieID
    WHERE UPPER(m.Genre) = UPPER(p_genre)
      AND t.Status <> 'CANCELLED';

    RETURN v_avg_price;
END;
/


-- Function 2: Calculate Total Spending by Customer
CREATE OR REPLACE FUNCTION FN_TOTAL_CUSTOMER_SPENDING (
    p_customer_id IN NUMBER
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



-- Function 3: Get Most Watched Movie
CREATE OR REPLACE FUNCTION FN_MOST_WATCHED_MOVIE
RETURN VARCHAR2
IS
    v_movie_title MOVIES.Title%TYPE;
    v_ticket_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_ticket_count
    FROM TICKETS
    WHERE Status <> 'CANCELLED';

    IF v_ticket_count = 0 THEN
        RETURN '0';
    END IF;

    SELECT Title
    INTO v_movie_title
    FROM (
        SELECT m.Title
        FROM MOVIES m
        JOIN TICKETS t
            ON m.MovieID = t.MovieID
        WHERE t.Status <> 'CANCELLED'
        GROUP BY m.MovieID, m.Title
        ORDER BY COUNT(t.TicketID) DESC, m.MovieID
    )
    WHERE ROWNUM = 1;

    RETURN v_movie_title;
END;
/


-- ==========================================
-- PART (E): SELL TICKET PROCEDURE
-- EXECUTED BY: USER1
-- ==========================================

CREATE OR REPLACE PROCEDURE SELL_TICKET (
    p_movie_id IN NUMBER,
    p_customer_id IN NUMBER,
    p_show_date IN DATE
)
IS
    v_capacity MOVIES.ShowCapacity%TYPE;
    v_ticket_price MOVIES.TicketPrice%TYPE;
    v_movie_count NUMBER;
    v_customer_count NUMBER;
    v_sold_count NUMBER;
BEGIN
    -- Check if Movie Exists
    SELECT COUNT(*)
    INTO v_movie_count
    FROM MOVIES
    WHERE MovieID = p_movie_id;

    IF v_movie_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Movie does not exist');
    END IF;

    -- Check if Customer Exists
    SELECT COUNT(*)
    INTO v_customer_count
    FROM CUSTOMERS
    WHERE CustomerID = p_customer_id;

    IF v_customer_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Customer does not exist');
    END IF;

    -- Get Movie Capacity and Ticket Price
    SELECT ShowCapacity, TicketPrice
    INTO v_capacity, v_ticket_price
    FROM MOVIES
    WHERE MovieID = p_movie_id;

    -- Count Non-Cancelled Tickets for the Same Show
    SELECT COUNT(*)
    INTO v_sold_count
    FROM TICKETS
    WHERE MovieID = p_movie_id
      AND ShowDate = p_show_date
      AND Status <> 'CANCELLED';

    -- Check if the Show is Sold Out
    IF v_sold_count >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 'Show is sold out');
    END IF;

    -- Insert New Ticket
    INSERT INTO TICKETS (
        TicketID, MovieID, CustomerID, ShowDate, Price, Status
    )
    VALUES (
        TICKETS_SEQ.NEXTVAL,
        p_movie_id,
        p_customer_id,
        p_show_date,
        v_ticket_price,
        'VALID'
    );
END;
/
-- Grant Permission to Execute SELL_TICKET to USER2
GRANT EXECUTE ON SELL_TICKET TO USER2;

-- ==========================================
-- PART (H): CREATE VIEWS
-- EXECUTED BY: USER1
-- ==========================================

-- View 1: Ticket Details
CREATE OR REPLACE VIEW V_TICKETS_DETAILS AS
SELECT
    t.TicketID,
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
    ON t.MovieID = m.MovieID;

-- View 2: Ticket Summary by Genre
CREATE OR REPLACE VIEW V_TICKETS_SUMMARY AS
SELECT
    m.Genre,
    COUNT(t.TicketID) AS TotalTickets,
    NVL(SUM(t.Price), 0) AS TotalRevenue
FROM MOVIES m
LEFT JOIN TICKETS t
    ON m.MovieID = t.MovieID
   AND t.Status <> 'CANCELLED'
GROUP BY m.Genre;
