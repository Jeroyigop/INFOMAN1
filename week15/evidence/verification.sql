-- Execute each section only after opening a fresh session as the named account.
-- The identity query is essential: USER() is the client; CURRENT_USER() is the matched grant account.
SELECT USER() AS client_identity, CURRENT_USER() AS matched_account, DATABASE() AS selected_database;
SHOW GRANTS;

-- As capstone_app: existing application CRUD should work through the API.
-- This DDL probe must be denied (typically ERROR 1142):
-- CREATE TABLE week14_lab.week15_runtime_probe (id BIGINT);

-- As capstone_report: approved view read must work:
-- SELECT pet_id, pet_name, species, visit_id, visit_at, visit_type, fee, responsible_owner
-- FROM week14_lab.pet_visit_report;
--
-- These report-account operations must be denied:
-- SELECT * FROM week14_lab.pet;
-- UPDATE week14_lab.pet SET name = name WHERE id = 1;
--
-- After the maintainer revokes view SELECT, open a fresh report session and repeat the view SELECT:
-- it must fail. After the maintainer restores only the view SELECT, reconnect and repeat it:
-- it must succeed.
