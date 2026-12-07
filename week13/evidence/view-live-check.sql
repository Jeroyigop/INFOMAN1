USE week13;

SELECT visit_id, pet_name, responsible_owner, visit_at, fee
FROM pet_visit_report
WHERE visit_id = 1;

SELECT pet_id, pet_name, visit_id, responsible_owner, fee
FROM pet_visit_report
WHERE pet_id = 4;

START TRANSACTION;

UPDATE vet_visit
SET fee = fee + 1.00
WHERE id = 1;

SELECT visit_id, pet_name, responsible_owner, visit_at, fee
FROM pet_visit_report
WHERE visit_id = 1;

ROLLBACK;

SELECT visit_id, pet_name, responsible_owner, visit_at, fee
FROM pet_visit_report
WHERE visit_id = 1;
