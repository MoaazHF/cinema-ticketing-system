-- USER1: create stored procedure SELL_TICKET
CREATE OR REPLACE PROCEDURE SELL_TICKET (
    movie_id    MOVIES.MovieID%TYPE,
    customer_id CUSTOMERS.CustomerID%TYPE,
    show_date   TICKETS.ShowDate%TYPE
)
AS
    ticket_price    MOVIES.TicketPrice%TYPE;
    show_capacity   MOVIES.ShowCapacity%TYPE;
    found_customer  CUSTOMERS.CustomerID%TYPE;
    booked_count    NUMBER;
    new_ticket_id   TICKETS.TicketID%TYPE;
BEGIN
    -- Check whether the movie exists and read its price and capacity
    BEGIN
        SELECT TicketPrice, ShowCapacity
        INTO ticket_price, show_capacity
        FROM MOVIES
        WHERE MovieID = movie_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Movie ID ' || movie_id || ' does not exist.');
    END;

    -- Check whether the customer exists
    BEGIN
        SELECT CustomerID
        INTO found_customer
        FROM CUSTOMERS
        WHERE CustomerID = customer_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Customer ID ' || customer_id || ' does not exist.');
    END;

    -- Check seat availability for this movie and exact show date/time
    BEGIN
        SELECT COUNT(*)
        INTO booked_count
        FROM TICKETS
        WHERE MovieID = movie_id
          AND ShowDate = show_date
          AND Status <> 'CANCELLED';

        IF booked_count >= show_capacity THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'Show is sold out for Movie ID ' || movie_id ||
                ' on ' || TO_CHAR(show_date, 'YYYY-MM-DD HH24:MI') || '.'
            );
        END IF;
    END;

    -- Generate the next ticket ID and insert the new VALID ticket

    new_ticket_id := tickets_seq.NEXTVAL;

    INSERT INTO TICKETS (TicketID, MovieID, CustomerID, ShowDate, Price, Status)
    VALUES (new_ticket_id, movie_id, customer_id, show_date, ticket_price, 'VALID');

    DBMS_OUTPUT.PUT_LINE(
        'Ticket sold successfully. TicketID = ' || new_ticket_id ||
        ', Price = ' || ticket_price || ', Status = VALID'
    );
END SELL_TICKET;
/