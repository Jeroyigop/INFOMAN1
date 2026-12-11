-- INFOMAN1 Week 17 — Access Control Template (release/access_control.sql)
-- Run AFTER views.sql. DBA executes on the target database.
-- REPLACE PASSWORD PLACEHOLDERS LOCALLY. Never commit real secrets.

USE webdev2_week17_release;

-- ============================================================================
-- RUNTIME APPLICATION ACCOUNT
-- Least privilege: data DML only. No DDL, no admin.
-- ============================================================================
-- Drop and recreate to ensure clean grants (safe on disposable DB)
DROP USER IF EXISTS 'webdev2_week17_app'@'localhost';

CREATE USER 'webdev2_week17_app'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_RUNTIME_SECRET';

GRANT SELECT, INSERT, UPDATE, DELETE
  ON webdev2_week17_release.*
  TO 'webdev2_week17_app'@'localhost';

-- Explicitly deny (for clarity; default is no privilege)
REVOKE CREATE, ALTER, DROP, TRUNCATE, REFERENCES, INDEX, CREATE VIEW, SHOW VIEW
  ON webdev2_week17_release.*
  FROM 'webdev2_week17_app'@'localhost';

-- ============================================================================
-- BACKUP ACCOUNT (separate from runtime)
-- Minimal privileges for mysqldump --single-transaction
-- ============================================================================
DROP USER IF EXISTS 'webdev2_week17_backup'@'localhost';

CREATE USER 'webdev2_week17_backup'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_BACKUP_SECRET';

GRANT SELECT, LOCK TABLES, SHOW VIEW, PROCESS
  ON webdev2_week17_release.*
  TO 'webdev2_week17_backup'@'localhost';

-- ============================================================================
-- RESTORE ACCOUNT (separate from runtime)
-- Minimal privileges for mysql import
-- ============================================================================
DROP USER IF EXISTS 'webdev2_week17_restore'@'localhost';

CREATE USER 'webdev2_week17_restore'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_LOCAL_RESTORE_SECRET';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP, INDEX, LOCK TABLES
  ON webdev2_week17_release.*
  TO 'webdev2_week17_restore'@'localhost';

-- ============================================================================
-- DBA ACCOUNT (for schema installation only)
-- Full privileges on this database only. Not for application runtime.
-- ============================================================================
-- DROP USER IF EXISTS 'webdev2_week17_dba'@'localhost';
-- CREATE USER 'webdev2_week17_dba'@'localhost' IDENTIFIED BY 'REPLACE_WITH_DBA_SECRET';
-- GRANT ALL PRIVILEGES ON webdev2_week17_release.* TO 'webdev2_week17_dba'@'localhost';

-- ============================================================================
-- Verification
-- ============================================================================
-- SHOW GRANTS FOR 'webdev2_week17_app'@'localhost';
-- Expected: GRANT SELECT, INSERT, UPDATE, DELETE ON `webdev2_week17_release`.* TO ...
-- No CREATE, ALTER, DROP, TRUNCATE, GRANT OPTION.