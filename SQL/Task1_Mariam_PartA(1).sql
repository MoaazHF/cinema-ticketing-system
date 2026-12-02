-- =====================================================
-- Project 12: Cinema Ticketing System
-- Task 1 (Mariam): Part (a) 
-- Every session below must be connected with service name FREEPDB1

-- Passwords:
--   MANAGER_USER = Manager123
--   USER1        = User123
--   USER2        = User456
-- =====================================================


-- =====================================================
-- SECTION 1 - DBA
-- Connection: SYS as SYSDBA on FREEPDB1
-- =====================================================

-- DBA: create MANAGER_ROLE
CREATE ROLE MANAGER_ROLE;

-- DBA: grant the required system privileges to MANAGER_ROLE
GRANT CREATE SESSION, CREATE USER, ALTER USER, GRANT ANY PRIVILEGE TO MANAGER_ROLE;

-- DBA: grant SELECT on SYS.V_$SESSION to MANAGER_ROLE
GRANT SELECT ON SYS.V_$SESSION TO MANAGER_ROLE;

-- DBA: create MANAGER_USER
CREATE USER MANAGER_USER IDENTIFIED BY Manager123;

-- DBA: grant MANAGER_ROLE to MANAGER_USER
GRANT MANAGER_ROLE TO MANAGER_USER;


-- =====================================================
-- SECTION 2 - MANAGER
-- Connection: MANAGER_USER on FREEPDB1
-- =====================================================

-- Manager: create USER1 (object owner)
CREATE USER USER1 IDENTIFIED BY User123;

-- Manager: create USER2 (data entry)
CREATE USER USER2 IDENTIFIED BY User456;

-- Manager: Grant CREATE SESSION to USER1 with ADMIN OPTION
GRANT CREATE SESSION TO USER1 WITH ADMIN OPTION;

-- Manager: Grant object creation privileges to USER1
GRANT CREATE TABLE,
      CREATE SEQUENCE,
      CREATE VIEW,
      CREATE PROCEDURE,
      CREATE TRIGGER
TO USER1;

-- Manager: Grant unlimited quota to USER1
ALTER USER USER1 QUOTA UNLIMITED ON USERS;

-- =====================================================
-- SECTION 3 - USER1
-- Connection: USER1 on FREEPDB1
-- =====================================================

-- USER1: grant CREATE SESSION to USER2
GRANT CREATE SESSION TO USER2;
