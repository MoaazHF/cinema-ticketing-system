/* ============================================================================
   Project 12: Cinema Ticketing System
   Course:     Database Systems 2 (Oracle SQL & PL/SQL)
   Member:     Mostafa
   Part:       Task 3, Part (d) - Three Functions
   Owner:      USER1 (Pluggable DB: FREEPDB1)

   Run Order:
     1. Mariam - Task 1 Part (a) steps 1-3 (Task1_Mariam_PartA(1).sql)
     2. Sama   - Task 2 tables, grants, data (Sama_Task2_USER1(2).sql, Sama_Task2_USER2(3).sql)
     3. Mariam - Task 1 verification & Part (c) (Task1_Mariam_Verification(4).sql, Task1_Mariam_PartC(5).sql)
     4. Mostafa - Task 3 Part (d) functions (this file, then Task3_Mostafa_PartD_Tests.sql)
     5. Marwan - Task 4 Part (e) procedure (runs AFTER this file)

   Functions Included:
     1. FN_AVG_PRICE_BY_GENRE(p_genre)
        Returns the average TICKETS.Price for movies of the given Genre
        (joined to MOVIES), excluding Status = 'CANCELLED'. Returns 0 if none.
     2. FN_CUSTOMER_TOTAL_SPENDING(p_customer_id)
        Returns the total TICKETS.Price spent by the given customer,
        excluding Status = 'CANCELLED'. Returns 0 if none.
     3. FN_MOST_WATCHED_MOVIE
        Returns the Title of the movie with the most non-cancelled tickets.
        Ties are broken by smallest MovieID. Returns NULL if no non-cancelled
        tickets exist.

   Assumptions:
     - Connect as USER1 to FREEPDB1.
     - Genre matching in FN_AVG_PRICE_BY_GENRE uses UPPER(...) so lookups are
       case-insensitive (e.g. 'Sci-Fi' and 'sci-fi' both match).
     - FN_MOST_WATCHED_MOVIE returns NULL on NO_DATA_FOUND (when there are no
       non-cancelled tickets in TICKETS).
   ============================================================================ */


-- Run by: USER1 - Create function FN_AVG_PRICE_BY_GENRE
CREATE OR REPLACE FUNCTION FN_AVG_PRICE_BY_GENRE (
    p_genre IN MOVIES.Genre%TYPE
)
RETURN NUMBER
AS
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
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END FN_AVG_PRICE_BY_GENRE;
/


-- Run by: USER1 - Create function FN_CUSTOMER_TOTAL_SPENDING
CREATE OR REPLACE FUNCTION FN_CUSTOMER_TOTAL_SPENDING (
    p_customer_id IN CUSTOMERS.CustomerID%TYPE
)
RETURN NUMBER
AS
    v_total_spending NUMBER;
BEGIN
    SELECT NVL(SUM(t.Price), 0)
    INTO v_total_spending
    FROM TICKETS t
    WHERE t.CustomerID = p_customer_id
      AND t.Status <> 'CANCELLED';

    RETURN v_total_spending;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END FN_CUSTOMER_TOTAL_SPENDING;
/


-- Run by: USER1 - Create function FN_MOST_WATCHED_MOVIE
CREATE OR REPLACE FUNCTION FN_MOST_WATCHED_MOVIE
RETURN VARCHAR2
AS
    v_movie_title MOVIES.Title%TYPE;
BEGIN
    SELECT m.Title
    INTO v_movie_title
    FROM TICKETS t
    JOIN MOVIES m
      ON t.MovieID = m.MovieID
    WHERE t.Status <> 'CANCELLED'
    GROUP BY m.MovieID, m.Title
    ORDER BY COUNT(*) DESC, m.MovieID ASC
    FETCH FIRST 1 ROW ONLY;

    RETURN v_movie_title;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END FN_MOST_WATCHED_MOVIE;
/
