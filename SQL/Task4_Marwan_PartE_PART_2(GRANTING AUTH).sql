-- USER1: allow USER2 to execute SELL_TICKET
GRANT EXECUTE ON SELL_TICKET TO USER2;

-- USER1: confirm EXECUTE privilege on SELL_TICKET was granted to USER2
SELECT GRANTEE, TABLE_NAME, PRIVILEGE
FROM USER_TAB_PRIVS_MADE
WHERE TABLE_NAME = 'SELL_TICKET';


-------------------------------------------------------------
-- BELOW ARE SOME TEST CASES FOR THE SELL_TICKET PROCEDURE --
-------------------------------------------------------------

-- USER1: Test 1 (Success) - sell ticket for Joker (MovieID 5) to Ahmed (CustomerID 1)
BEGIN
    SELL_TICKET(5, 1, TO_DATE('2026-12-07 20:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/

-- USER1: Test 2 (Fail -20001) - Inception (MovieID 1) at 2026-12-05 18:00 already has 2/2 seats taken
BEGIN
    SELL_TICKET(1, 3, TO_DATE('2026-12-05 18:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected failure (-20001): ' || SQLERRM);
END;
/

-- USER1: Test 3 (Fail -20002) - MovieID 999 does not exist
BEGIN
    SELL_TICKET(999, 1, TO_DATE('2026-12-07 20:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected failure (-20002): ' || SQLERRM);
END;
/

-- USER1: Test 4 (Fail -20003) - CustomerID 999 does not exist
BEGIN
    SELL_TICKET(2, 999, TO_DATE('2026-12-07 20:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected failure (-20003): ' || SQLERRM);
END;
/

-- USER2: Test 5 (Success as USER2) - sell ticket for Titanic (MovieID 2) to Sara (CustomerID 4)
BEGIN
    USER1.SELL_TICKET(2, 4, TO_DATE('2026-12-05 19:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/