-- SANITIZED TEMPLATE ONLY. Do not execute unchanged.
-- Copy this file outside the repository, replace both password tokens locally,
-- then execute as an authorized administrator on a disposable development server.
-- This targets the Week 14 disposable database; never silently change this to production.

USE week14_lab;

-- IF NOT EXISTS preserves an existing password. If an account exists, inspect it and
-- rotate credentials separately only when authorized; do not DROP or overwrite it here.
CREATE USER IF NOT EXISTS 'capstone_app'@'localhost'
  IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
CREATE USER IF NOT EXISTS 'capstone_report'@'localhost'
  IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

-- Runtime privileges match current endpoints: CRUD pets and owners; read/create visits.
-- No schema DDL, GRANT, system-table access, or visit update/delete is needed.
GRANT SELECT, INSERT, UPDATE, DELETE
  ON week14_lab.pet
  TO 'capstone_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE
  ON week14_lab.pet_owner
  TO 'capstone_app'@'localhost';
GRANT SELECT, INSERT
  ON week14_lab.vet_visit
  TO 'capstone_app'@'localhost';

-- The report account gets only the approved definer-secured view.
GRANT SELECT
  ON week14_lab.pet_visit_report
  TO 'capstone_report'@'localhost';

SHOW GRANTS FOR 'capstone_app'@'localhost';
SHOW GRANTS FOR 'capstone_report'@'localhost';
SHOW CREATE VIEW week14_lab.pet_visit_report;

-- REVOKE/restore demonstration. Run these statements as the maintainer at the indicated
-- points, then reconnect as capstone_report for each read test:
-- REVOKE SELECT ON week14_lab.pet_visit_report FROM 'capstone_report'@'localhost';
-- GRANT SELECT ON week14_lab.pet_visit_report TO 'capstone_report'@'localhost';

-- Session-specific probes are intentionally comments: do not run them as the maintainer.
-- Connected as capstone_app: CREATE TABLE week14_lab.week15_runtime_probe (id BIGINT);
-- Expected: denied (typically ERROR 1142). If it succeeds, stop and have the maintainer
-- remove only that probe table and inspect the effective grants before proceeding.
--
-- Connected as capstone_report: SELECT * FROM week14_lab.pet_visit_report;
-- Expected: succeeds.
-- Connected as capstone_report: SELECT * FROM week14_lab.pet;
-- Expected: denied; the report user has no base-table SELECT.
-- Connected as capstone_report: UPDATE week14_lab.pet SET name = name WHERE id = 1;
-- Expected: denied.
-- After REVOKE, reconnect as capstone_report and repeat the view SELECT; it must be denied.
-- After restoring only the view SELECT, reconnect and verify the view SELECT succeeds again.
