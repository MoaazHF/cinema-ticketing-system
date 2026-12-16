
-- ==========================================
-- PROJECT 12: CINEMA TICKETING SYSTEM
-- PART (A): USERS, ROLES AND PRIVILEGES
-- EXECUTED BY: SYS AS SYSDBA
-- ==========================================

-- Create Manager Role
CREATE ROLE MANAGER_ROLE;

-- Grant System Privileges to Manager Role
GRANT CREATE SESSION, CREATE USER, ALTER USER,
      GRANT ANY PRIVILEGE
TO MANAGER_ROLE;

-- Grant Access to Session Information
GRANT SELECT ON SYS.V_$SESSION TO MANAGER_ROLE;

-- Create Manager User
CREATE USER MANAGER_USER IDENTIFIED BY Manager123;

-- Grant Manager Role to Manager User
GRANT MANAGER_ROLE TO MANAGER_USER;
