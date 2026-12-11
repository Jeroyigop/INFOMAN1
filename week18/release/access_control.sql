-- INFOMAN1 Week 18 — Final Access Control Template (release/access_control.sql)
-- Run AFTER views.sql. DBA executes on the target database.
-- REPLACE PASSWORD PLACEHOLDERS LOCALLY. Never commit real secrets.

USE webdev2_finals;

-- ============================================================================
-- RUNTIME APPLICATION ACCOUNT
-- Least privilege: data DML only. No DDL, no admin.
-- ============================================================================
-- Drop and recreate to ensure clean grants (safe on disposable DB)
DROP USER IF EXISTS 'webdev2_finals_app'@'localhost';

CREATE USER 'webdev2_finals_app'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_RUNTIME_SECRET';

GRANT SELECT, INSERT, UPDATE, DELETE
  ON webdev2_finals.*
  TO 'webdev2_finals_app'@'localhost';

-- Explicitly deny (for clarity; default is no privilege)
REVOKE CREATE, ALTER, DROP, TRUNCATE, REFERENCES, INDEX, CREATE VIEW, SHOW VIEW
  ON webdev2_finals.*
  FROM 'webdev2_finals_app'@'localhost';

-- ============================================================================
-- BACKUP ACCOUNT (separate from runtime)
-- Minimal privileges for mysqldump --single-transaction
-- ============================================================================
DROP USER IF EXISTS 'webdev2_finals_backup'@'localhost';

CREATE USER 'webdev2_finals_backup'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_BACKUP_SECRET';

GRANT SELECT, LOCK TABLES, SHOW VIEW, PROCESS
  ON webdev2_finals.*
  TO 'webdev2_finals_backup'@'localhost';

-- ============================================================================
-- RESTORE ACCOUNT (separate from runtime)
-- Minimal privileges for mysql import
-- ============================================================================
DROP USER IF EXISTS 'webdev2_finals_restore'@'localhost';

CREATE USER 'webdev2_finals_restore'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_RESTORE_SECRET';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP, INDEX, LOCK TABLES
  ON webdev2_finals.*
  TO 'webdev2_finals_restore'@'localhost';

-- ============================================================================
-- READ-ONLY REPORT ACCOUNT (for view access demonstration)
-- ============================================================================
DROP USER IF EXISTS 'webdev2_finals_report'@'localhost';

CREATE USER 'webdev2_finals_report'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_REPORT_SECRET';

GRANT SELECT
  ON webdev2_finals.pet_visit_report
  TO 'webdev2_finals_report'@'localhost';

-- Note: SQL SECURITY INVOKER means this account also needs SELECT on base tables
-- to actually query the view. Grant base table SELECT for functional report access:
GRANT SELECT
  ON webdev2_finals.pet TO 'webdev2_finals_report'@'localhost';
GRANT SELECT
  ON webdev2_finals.pet_owner TO 'webdev2_finals_report'@'localhost';
GRANT SELECT
  ON webdev2_finals.vet_visit TO 'webdev2_finals_report'@'localhost';

-- ============================================================================
-- DBA ACCOUNT (for schema installation only)
-- Full privileges on this database only. Not for application runtime.
-- ============================================================================
-- DROP USER IF EXISTS 'webdev2_finals_dba'@'localhost';
-- CREATE USER 'webdev2_finals_dba'@'localhost' IDENTIFIED BY 'REPLACE_WITH_DBA_SECRET';
-- GRANT ALL PRIVILEGES ON webdev2_finals.* TO 'webdev2_finals_dba'@'localhost';

-- ============================================================================
-- Verification
-- ============================================================================
-- SHOW GRANTS FOR 'webdev2_finals_app'@'localhost';
-- Expected: GRANT SELECT, INSERT, UPDATE, DELETE ON `webdev2_finals`.* TO ...
-- No CREATE, ALTER, DROP, TRUNCATE, GRANT OPTION.
--
-- SHOW GRANTS FOR 'webdev2_finals_report'@'localhost';
-- Expected: GRANT SELECT ON `webdev2_finals`.`pet_visit_report` TO ...
-- Plus base table SELECT grants.