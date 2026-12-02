-- =====================================================
-- Project 12: Cinema Ticketing System
-- Task 1 (Mariam): Part (c)
-- Run AFTER Sama's work and after the Part (a) verification file
-- Every session must be connected with service name FREEPDB1
-- =====================================================


-- =====================================================
-- SECTION C1 - MANAGER
-- Connection: MANAGER_USER on FREEPDB1
-- =====================================================

-- Manager: lock USER2
ALTER USER USER2 ACCOUNT LOCK;

-- Manager: unlock USER2 (do not leave it locked)
ALTER USER USER2 ACCOUNT UNLOCK;

-- Manager: change the quota of USER2 on the USERS tablespace
ALTER USER USER2 QUOTA 10M ON USERS;

-- Manager: show the current session username, SID and SERIAL#
SELECT USERNAME, SID, SERIAL#
FROM V$SESSION
WHERE SID = SYS_CONTEXT('USERENV', 'SID');

-- =====================================================
-- SECTION C2 - DBA
-- Connection: SYS as SYSDBA on FREEPDB1
-- =====================================================

-- DBA: confirm USER2 is not left locked (ACCOUNT_STATUS must be OPEN)
SELECT USERNAME, ACCOUNT_STATUS
FROM DBA_USERS
WHERE USERNAME = 'USER2';
