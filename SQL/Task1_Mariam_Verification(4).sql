-- =====================================================
-- Project 12: Cinema Ticketing System
-- Task 1 (Mariam): Part (a) verification (read-only queries)
-- Run this file ONLY after:
--   1) Task1_Mariam(A).sql        (DBA, Manager, USER1)
--   2) Sama_Task2_USER1(B.1).sql  (USER1)
--   3) Sama_Task2_USER2(B.2).sql  (USER2)
-- Every session must be connected with service name FREEPDB1
-- =====================================================


-- =====================================================
-- PART (a) VERIFICATION
-- =====================================================

-- =====================================================
-- SECTION V1 - DBA
-- Connection: SYS as SYSDBA on FREEPDB1
-- =====================================================

-- DBA: verify the role granted to MANAGER_USER
SELECT GRANTEE, GRANTED_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE = 'MANAGER_USER';

-- DBA: verify the system privileges of MANAGER_ROLE
SELECT GRANTEE, PRIVILEGE, ADMIN_OPTION
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'MANAGER_ROLE'
ORDER BY PRIVILEGE;

-- DBA: verify the object privilege of MANAGER_ROLE on SYS.V_$SESSION
SELECT GRANTEE, OWNER, TABLE_NAME, PRIVILEGE
FROM DBA_TAB_PRIVS
WHERE GRANTEE = 'MANAGER_ROLE';

-- DBA: verify the direct system privileges of USER1 (CREATE SESSION with ADMIN OPTION)
SELECT GRANTEE, PRIVILEGE, ADMIN_OPTION
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'USER1'
ORDER BY PRIVILEGE;


-- DBA: verify the system privileges of USER2 (CREATE SESSION granted by USER1)
SELECT GRANTEE, PRIVILEGE, ADMIN_OPTION
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'USER2';

-- DBA: verify the object privileges received by USER2 and MANAGER_USER
SELECT GRANTEE, OWNER, TABLE_NAME, GRANTOR, PRIVILEGE, GRANTABLE
FROM DBA_TAB_PRIVS
WHERE GRANTEE IN ('USER2', 'MANAGER_USER')
ORDER BY GRANTEE, TABLE_NAME, PRIVILEGE;


-- =====================================================
-- SECTION V2 - MANAGER
-- Connection: MANAGER_USER on FREEPDB1
-- =====================================================

-- Manager: verify the system privileges received through MANAGER_ROLE
SELECT ROLE, PRIVILEGE
FROM ROLE_SYS_PRIVS
WHERE ROLE = 'MANAGER_ROLE'
ORDER BY PRIVILEGE;

-- Manager: verify the object privileges received through MANAGER_ROLE
SELECT ROLE, OWNER, TABLE_NAME, PRIVILEGE
FROM ROLE_TAB_PRIVS;

-- Manager: verify the object privilege received from USER2 (GRANT OPTION demonstration)
SELECT OWNER, TABLE_NAME, GRANTOR, PRIVILEGE, GRANTABLE
FROM USER_TAB_PRIVS_RECD
ORDER BY OWNER, TABLE_NAME, PRIVILEGE;

-- =====================================================
-- SECTION V3 - USER1
-- Connection: USER1 on FREEPDB1
-- =====================================================

-- USER1: verify own system privileges (CREATE SESSION must show ADMIN_OPTION = YES)
SELECT PRIVILEGE, ADMIN_OPTION
FROM USER_SYS_PRIVS
ORDER BY PRIVILEGE;

-- USER1: verify the object privileges granted by USER1 to USER2
SELECT GRANTEE, TABLE_NAME, PRIVILEGE, GRANTABLE
FROM USER_TAB_PRIVS_MADE
ORDER BY GRANTEE, TABLE_NAME, PRIVILEGE;


-- =====================================================
-- SECTION V4 - USER2
-- Connection: USER2 on FREEPDB1
-- =====================================================

-- USER2: verify own system privileges
SELECT PRIVILEGE, ADMIN_OPTION
FROM USER_SYS_PRIVS
ORDER BY PRIVILEGE;

-- USER2: verify the object privileges received from USER1
SELECT OWNER, TABLE_NAME, GRANTOR, PRIVILEGE, GRANTABLE
FROM USER_TAB_PRIVS_RECD
ORDER BY OWNER, TABLE_NAME, PRIVILEGE;

-- USER2: verify the object privilege passed on to MANAGER_USER (GRANT OPTION demonstration)
SELECT GRANTEE, OWNER, TABLE_NAME, GRANTOR, PRIVILEGE, GRANTABLE
FROM ALL_TAB_PRIVS_MADE
WHERE GRANTOR = 'USER2';
