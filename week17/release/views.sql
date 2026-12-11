-- INFOMAN1 Week 17 — Views (release/views.sql)
-- Run AFTER seed.sql.
-- Uses SQL SECURITY INVOKER so runtime privileges apply.

USE webdev2_week17_release;

-- ============================================================================
-- VIEW: pet_visit_report
-- Joins pet, vet_visit, pet_owner. LEFT JOIN preserves pets without visits.
-- ============================================================================
CREATE OR REPLACE SQL SECURITY INVOKER VIEW pet_visit_report AS
SELECT
  p.id AS pet_id,
  p.microchip_number AS microchip_number,
  p.name AS pet_name,
  p.species AS species,
  p.breed AS breed,
  v.id AS visit_id,
  v.visit_at AS visit_at,
  v.visit_type AS visit_type,
  v.fee AS fee,
  o.id AS responsible_owner_id,
  o.full_name AS responsible_owner,
  o.email AS owner_email
FROM pet AS p
LEFT JOIN vet_visit AS v
  ON v.pet_id = p.id
LEFT JOIN pet_owner AS o
  ON o.id = v.owner_id;

-- ============================================================================
-- Verification queries
-- ============================================================================
-- SELECT COUNT(*) AS total_rows FROM pet_visit_report;
-- Expected: 5 (Clover has 2 visits, Milo 1, Scout 1, Poppy 0)
-- 
-- SELECT COUNT(DISTINCT pet_id) AS distinct_pets FROM pet_visit_report;
-- Expected: 4
--
-- SELECT COUNT(visit_id) AS visit_rows FROM pet_visit_report;
-- Expected: 4
--
-- SELECT SUM(fee) AS total_fees FROM pet_visit_report;
-- Expected: 2300.00