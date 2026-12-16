-- ==========================================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- FILE 2 OF 7 | RUN AS: MANAGER_USER | RUN ONCE
-- ==========================================================

-- ==========================================================
-- PART (A): CREATE USERS AND GRANT SYSTEM PRIVILEGES
-- ==========================================================

-- USER1 = object owner, USER2 = data entry
CREATE USER USER1 IDENTIFIED BY User123;
CREATE USER USER2 IDENTIFIED BY User456;

-- ADMIN OPTION: USER1 can pass CREATE SESSION on to USER2
GRANT CREATE SESSION TO USER1 WITH ADMIN OPTION;

-- Granted directly, not through a role, because PL/SQL objects need direct grants
GRANT CREATE TABLE, CREATE SEQUENCE, CREATE VIEW,
      CREATE PROCEDURE, CREATE TRIGGER
TO USER1;

-- Allow USER1 to store data
ALTER USER USER1 QUOTA UNLIMITED ON USERS;

-- ==========================================================
-- PART (C): ALTER USER AND SESSION INFORMATION
-- ==========================================================

-- Lock USER2, then unlock it again
ALTER USER USER2 ACCOUNT LOCK;
ALTER USER USER2 ACCOUNT UNLOCK;

-- Show the current session: must be MANAGER_USER
SELECT USERNAME, SID, SERIAL#
FROM V$SESSION
WHERE SID = SYS_CONTEXT('USERENV', 'SID');
