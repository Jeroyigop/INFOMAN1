-- INFOMAN1 Week 16 — verification.sql
-- Report verification, constraint tests, and EXPLAIN query
-- Prerequisites, isolation, and deliberate errors identified
-- Run against a disposable MySQL 8.0.46 database named `week16_verify`
-- with the restricted application account (SELECT, INSERT, UPDATE, DELETE only)

-- ============================================================================
-- PREREQUISITES AND ISOLATION
-- ============================================================================
-- 1. Create a DEDICATED disposable database for this verification:
--    CREATE DATABASE week16_verify CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
-- 2. Create the restricted application account (DBA only):
--    CREATE USER 'week16_verify_app'@'localhost' IDENTIFIED BY 'local_test_secret';
--    GRANT SELECT, INSERT, UPDATE, DELETE ON week16_verify.* TO 'week16_verify_app'@'localhost';
-- 3. Run schema.sql, seed.sql, views.sql from Week 13 (adapted to week16_verify) AS THE DBA.
-- 4. Connect AS 'week16_verify_app' for all tests below.
-- 5. NEVER run against a database containing real data. The seed uses fixed IDs.
-- 6. Deliberate errors are marked with -- DELIBERATE ERROR and expected to fail.

-- ============================================================================
-- SCHEMA SETUP (run as DBA on week16_verify)
-- ============================================================================
-- USE week16_verify;
-- SOURCE C:/Users/User/INFOMAN1/week13/schema.sql;  -- (with USE week16_verify;)
-- SOURCE C:/Users/User/INFOMAN1/week13/seed.sql;
-- SOURCE C:/Users/User/INFOMAN1/week13/views.sql;

-- ============================================================================
-- REPORT VERIFICATION: pet_visit_report
-- ============================================================================

-- 1. Row count and shape verification (expected 5 rows: 4 pets, pet 1 has 2 visits)
SELECT COUNT(*) AS total_rows FROM pet_visit_report;
-- Expected: 5

-- 2. Distinct pet count (LEFT JOIN preserves all pets)
SELECT COUNT(DISTINCT pet_id) AS distinct_pets FROM pet_visit_report;
-- Expected: 4

-- 3. Visit count (COUNT(visit_id) ignores NULL-extended rows)
SELECT COUNT(visit_id) AS visit_rows FROM pet_visit_report;
-- Expected: 4

-- 4. Fee sum (only non-NULL fees)
SELECT SUM(fee) AS total_fees FROM pet_visit_report;
-- Expected: 2300.00

-- 5. Full report output for manual comparison
SELECT
  pet_id,
  microchip_number,
  pet_name,
  species,
  breed,
  visit_id,
  visit_at,
  visit_type,
  fee,
  responsible_owner_id,
  responsible_owner,
  owner_email
FROM pet_visit_report
ORDER BY pet_id, visit_id;

-- Expected rows (manual calculation from seed):
-- pet_id=1 (Clover): 2 visits → 2 rows with visit_id 1,2; owner Mika Santos
-- pet_id=2 (Milo): 1 visit → 1 row with visit_id 3; owner Rafael Lim
-- pet_id=3 (Scout): 1 visit → 1 row with visit_id 4; owner Nina Reyes
-- pet_id=4 (Poppy): 0 visits → 1 row with all visit/owner columns NULL

-- 6. Verify LEFT JOIN behavior: filter in ON vs WHERE
-- Correct: filter in ON preserves unmatched pets
SELECT p.pet_name, v.visit_type
FROM pet p
LEFT JOIN vet_visit v ON v.pet_id = p.id AND v.visit_type = 'Vaccination';
-- Expected: Clover (Vaccination), Milo (NULL), Scout (NULL), Poppy (NULL) — 4 rows

-- Incorrect: filter in WHERE turns LEFT JOIN into INNER JOIN
-- DELIBERATE ERROR - demonstrates the anomaly
SELECT p.pet_name, v.visit_type
FROM pet p
LEFT JOIN vet_visit v ON v.pet_id = p.id
WHERE v.visit_type = 'Vaccination';
-- Expected: Only Clover — 1 row (Poppy, Milo, Scout lost)

-- 7. Aggregate with LEFT JOIN: COUNT(*) vs COUNT(child.id)
SELECT
  p.name AS pet_name,
  COUNT(*) AS count_star,
  COUNT(v.id) AS count_visit_id,
  COUNT(DISTINCT p.id) AS count_distinct_pet
FROM pet p
LEFT JOIN vet_visit v ON v.pet_id = p.id
GROUP BY p.id, p.name;
-- Expected:
-- Clover: count_star=2, count_visit_id=2, count_distinct_pet=1
-- Milo:   count_star=1, count_visit_id=1, count_distinct_pet=1
-- Scout:  count_star=1, count_visit_id=1, count_distinct_pet=1
-- Poppy:  count_star=1, count_visit_id=0, count_distinct_pet=1

-- ============================================================================
-- CONSTRAINT TESTS (run as restricted app user 'week16_verify_app')
-- ============================================================================

-- 8. Unique microchip constraint (REQ-UNIQUE-MICROCHIP)
-- First insert succeeds
INSERT INTO pet (microchip_number, name, species, breed)
VALUES ('VERIFY-CHIP-001', 'TestPet', 'Cat', 'Siamese');
-- Expected: 1 row inserted

-- Duplicate microchip must be rejected
-- DELIBERATE ERROR - expected to fail with ER_DUP_ENTRY (1062)
INSERT INTO pet (microchip_number, name, species, breed)
VALUES ('VERIFY-CHIP-001', 'TestPet2', 'Dog', 'Poodle');
-- Expected: ERROR 1062 (23000): Duplicate entry 'VERIFY-CHIP-001' for key 'pet.uq_pet_microchip'

-- Cleanup
DELETE FROM pet WHERE microchip_number = 'VERIFY-CHIP-001';

-- 9. Unique owner email constraint
INSERT INTO pet_owner (full_name, email, phone)
VALUES ('Verify Owner', 'verify.owner@test', '09170000000');
-- Expected: 1 row inserted

-- DELIBERATE ERROR - duplicate email
INSERT INTO pet_owner (full_name, email, phone)
VALUES ('Another Owner', 'verify.owner@test', NULL);
-- Expected: ERROR 1062 (23000): Duplicate entry 'verify.owner@test' for key 'pet_owner.uq_pet_owner_email'

-- Cleanup
DELETE FROM pet_owner WHERE email = 'verify.owner@test';

-- 10. NOT NULL constraints on required fields
-- DELIBERATE ERROR - microchip_number NOT NULL
INSERT INTO pet (name, species, breed) VALUES ('NoChip', 'Cat', 'Siamese');
-- Expected: ERROR 1364 (HY000): Field 'microchip_number' doesn't have a default value

-- DELIBERATE ERROR - name NOT NULL
INSERT INTO pet (microchip_number, species, breed) VALUES ('CHIP-NO-NAME', 'Cat', 'Siamese');
-- Expected: ERROR 1364 (HY000): Field 'name' doesn't have a default value

-- 11. CHECK constraints (non-blank, non-negative fee)
-- DELIBERATE ERROR - blank microchip fails CHECK
INSERT INTO pet (microchip_number, name, species, breed) VALUES ('   ', 'Valid', 'Cat', 'Siamese');
-- Expected: ERROR 3819 (HY000): Check constraint 'chk_pet_microchip_nonblank' is violated

-- DELIBERATE ERROR - negative fee fails CHECK
INSERT INTO vet_visit (pet_id, owner_id, visit_at, visit_type, fee)
VALUES (1, 1, '2026-12-01 10:00:00', 'Test', -100.00);
-- Expected: ERROR 3819 (HY000): Check constraint 'chk_vet_visit_fee_nonnegative' is violated

-- 12. Foreign key constraint: invalid pet_id rejected
-- DELIBERATE ERROR - pet_id 999 does not exist
INSERT INTO vet_visit (pet_id, owner_id, visit_at, visit_type, fee)
VALUES (999, 1, '2026-12-01 10:00:00', 'Test', 100.00);
-- Expected: ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`week16_verify`.`vet_visit`, CONSTRAINT `fk_vet_visit_pet` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`id`))

-- 13. Foreign key constraint: invalid owner_id rejected
-- DELIBERATE ERROR - owner_id 999 does not exist
INSERT INTO vet_visit (pet_id, owner_id, visit_at, visit_type, fee)
VALUES (1, 999, '2026-12-01 10:00:00', 'Test', 100.00);
-- Expected: ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`week16_verify`.`vet_visit`, CONSTRAINT `fk_vet_visit_owner` FOREIGN KEY (`owner_id`) REFERENCES `pet_owner` (`id`))

-- 14. FK delete RESTRICT: pet with visits cannot be deleted
-- DELIBERATE ERROR - pet 1 has visits
DELETE FROM pet WHERE id = 1;
-- Expected: ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`week16_verify`.`vet_visit`, CONSTRAINT `fk_vet_visit_pet` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`id`))

-- 15. FK delete RESTRICT: owner with visits cannot be deleted
-- DELIBERATE ERROR - owner 1 has visits
DELETE FROM pet_owner WHERE id = 1;
-- Expected: ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`week16_verify`.`vet_visit`, CONSTRAINT `fk_vet_visit_owner` FOREIGN KEY (`owner_id`) REFERENCES `pet_owner` (`id`))

-- 16. Valid delete: pet without visits can be deleted
INSERT INTO pet (microchip_number, name, species, breed)
VALUES ('VERIFY-DELETE-CHIP', 'ToDelete', 'Cat', 'Siamese');
-- Get the inserted ID
SET @del_pet_id = LAST_INSERT_ID();
DELETE FROM pet WHERE id = @del_pet_id;
-- Expected: 1 row deleted, no error

-- ============================================================================
-- TRANSACTION BEHAVIOR VERIFICATION (requires MySQL integration test execution)
-- ============================================================================
-- These are verified by M1 and M2 in the test matrix when run against MySQL.
-- The SQL below shows the expected state transitions.

-- M1: Successful commit
-- START TRANSACTION;
-- INSERT INTO pet (...) VALUES (...);           -- pet row
-- INSERT INTO pet_owner (...) VALUES (...);     -- owner row
-- INSERT INTO vet_visit (...) VALUES (...);     -- visit row
-- COMMIT;
-- SELECT ... confirms all three rows visible to new connection.

-- M2: Post-write rollback
-- START TRANSACTION;
-- INSERT INTO pet (...) VALUES (...);           -- pet row written
-- INSERT INTO pet_owner (...) VALUES (...);     -- owner row fails (duplicate email)
-- ROLLBACK;
-- SELECT ... confirms pet row NOT visible (rolled back).

-- ============================================================================
-- EXPLAIN ANALYSIS
-- ============================================================================

-- 17. EXPLAIN on the report's core join + aggregate query
EXPLAIN
SELECT p.id, p.name, p.species, COUNT(v.id) AS visit_count
FROM pet p
LEFT JOIN vet_visit v ON v.pet_id = p.id
GROUP BY p.id, p.name, p.species
ORDER BY p.id;

-- Expected plan (on 4-row seed):
-- pet: type=ALL (full scan, no WHERE filter)
-- vet_visit: type=ref, key=fk_vet_visit_pet (FK index used for join)
-- Extra: Using temporary; Using filesort (for GROUP BY + ORDER BY)

-- 18. EXPLAIN on filtered pet list (API pagination + species filter)
EXPLAIN
SELECT * FROM pet
WHERE species = 'Rabbit'
ORDER BY id
LIMIT 20 OFFSET 0;

-- Expected: type=ALL (no index on species); adding INDEX(species) would help
-- if species filter is common and table grows.

-- 19. EXPLAIN on visit lookup by pet (used in report and intake)
EXPLAIN
SELECT * FROM vet_visit WHERE pet_id = 1 ORDER BY visit_at;

-- Expected: type=ref, key=fk_vet_visit_pet (FK index covers this perfectly)

-- ============================================================================
-- PRIVILEGE DENIAL VERIFICATION (run as restricted app user)
-- ============================================================================

-- 20. Restricted account cannot DDL (CREATE TABLE, ALTER, DROP)
-- DELIBERATE ERROR - no CREATE privilege
CREATE TABLE test_priv (id INT);
-- Expected: ERROR 1142 (42000): CREATE command denied to user 'week16_verify_app'@'localhost' for table 'test_priv'

-- 21. Restricted account cannot GRANT/REVOKE
-- DELIBERATE ERROR - no GRANT privilege
GRANT SELECT ON week16_verify.* TO 'someuser'@'localhost';
-- Expected: ERROR 1142 (42000): GRANT command denied to user 'week16_verify_app'@'localhost'

-- 22. Restricted account cannot access other databases
-- DELIBERATE ERROR - no access to mysql schema
SELECT * FROM mysql.user;
-- Expected: ERROR 1142 (42000): SELECT command denied to user 'week16_verify_app'@'localhost' for table 'user'

-- 23. View privilege: SQL SECURITY INVOKER means view runs with caller's privileges
-- As restricted app user, SELECT on view works because underlying table SELECT is granted.
SELECT COUNT(*) FROM pet_visit_report;
-- Expected: 5 (succeeds because app user has SELECT on pet, vet_visit, pet_owner)

-- ============================================================================
-- ADDITIVE MIGRATIONS (if any were needed)
-- ============================================================================
-- No additive migrations were required in Week 16. The schema from Week 13
-- remained stable through Weeks 14-15. If a missing column/constraint had been
-- discovered, it would be recorded here with:
-- 1. Precondition (e.g., "column X does not exist")
-- 2. Migration SQL (ADD COLUMN, ADD CONSTRAINT, etc.)
-- 3. Ordering relative to other migrations
-- 4. Fresh-setup verification (run migration on empty DB)
-- 5. Upgrade verification (run migration on populated DB)

-- Example template (NOT executed):
-- -- MIGRATION: Add index on pet.species for filter performance
-- -- Precondition: INDEX idx_pet_species does not exist
-- -- ALTER TABLE pet ADD INDEX idx_pet_species (species);
-- -- Fresh setup: included in schema.sql
-- -- Upgrade: run ALTER on existing DB; verify with EXPLAIN

-- ============================================================================
-- CLEANUP NOTE
-- ============================================================================
-- After verification, DROP DATABASE week16_verify; (as DBA)
-- The restricted account 'week16_verify_app' should also be dropped.