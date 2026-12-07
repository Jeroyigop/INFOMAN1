-- Run in a second MySQL connection after transactions.sql has committed its success scenario.
USE week14_lab;

-- Successful intake must be visible after commit: one row from each table.
SELECT p.id AS pet_id, p.microchip_number, p.name AS pet_name,
       o.id AS owner_id, o.email, v.id AS visit_id, v.visit_type, v.fee
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.microchip_number = 'W14-SUCCESS-001';

-- The controlled failure must leave no pet or visit; the fixture owner is unchanged.
SELECT COUNT(*) AS failed_intake_pet_rows
FROM pet
WHERE microchip_number = 'W14-FAIL-001';
SELECT COUNT(*) AS failed_intake_visit_rows
FROM vet_visit AS v
JOIN pet AS p ON p.id = v.pet_id
WHERE p.microchip_number = 'W14-FAIL-001';
SELECT id, full_name, email, phone
FROM pet_owner
WHERE email = 'w14-seed@example.test';

-- After the full rollback in transactions.sql, the savepoint fixture is unchanged.
SELECT p.id, p.name, o.phone
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.id = 1;
