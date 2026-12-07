-- Week 14 transaction lab.
-- Run only against a fresh, disposable week14_lab schema; never point this at week13 or production.
-- This one-time script creates its test tables and seed rows before any transaction demonstration.
CREATE DATABASE IF NOT EXISTS week14_lab
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE week14_lab;

CREATE TABLE IF NOT EXISTS pet_owner (
  id BIGINT NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(254) NOT NULL,
  phone VARCHAR(30) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_pet_owner_email UNIQUE (email),
  CONSTRAINT chk_pet_owner_name_nonblank CHECK (CHAR_LENGTH(TRIM(full_name)) > 0),
  CONSTRAINT chk_pet_owner_email_nonblank CHECK (CHAR_LENGTH(TRIM(email)) > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pet (
  id BIGINT NOT NULL AUTO_INCREMENT,
  microchip_number VARCHAR(50) NOT NULL,
  name VARCHAR(100) NOT NULL,
  species VARCHAR(80) NOT NULL,
  breed VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_pet_microchip UNIQUE (microchip_number),
  CONSTRAINT chk_pet_microchip_nonblank CHECK (CHAR_LENGTH(TRIM(microchip_number)) > 0),
  CONSTRAINT chk_pet_name_nonblank CHECK (CHAR_LENGTH(TRIM(name)) > 0),
  CONSTRAINT chk_pet_species_nonblank CHECK (CHAR_LENGTH(TRIM(species)) > 0),
  CONSTRAINT chk_pet_breed_nonblank CHECK (CHAR_LENGTH(TRIM(breed)) > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vet_visit (
  id BIGINT NOT NULL AUTO_INCREMENT,
  pet_id BIGINT NOT NULL,
  owner_id BIGINT NOT NULL,
  visit_at DATETIME(6) NOT NULL,
  visit_type VARCHAR(80) NOT NULL,
  notes VARCHAR(500) NULL,
  fee DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (id),
  KEY fk_vet_visit_pet (pet_id),
  KEY fk_vet_visit_owner (owner_id),
  CONSTRAINT fk_vet_visit_pet FOREIGN KEY (pet_id) REFERENCES pet(id),
  CONSTRAINT fk_vet_visit_owner FOREIGN KEY (owner_id) REFERENCES pet_owner(id),
  CONSTRAINT chk_vet_visit_type_nonblank CHECK (CHAR_LENGTH(TRIM(visit_type)) > 0),
  CONSTRAINT chk_vet_visit_fee_nonnegative CHECK (fee >= 0)
) ENGINE=InnoDB;

-- Fresh-schema fixture. Expected initial state: one pet, one owner, one visit.
INSERT INTO pet_owner (id, full_name, email, phone)
VALUES (1, 'Week 14 Seed Owner', 'w14-seed@example.test', '09170000000');

INSERT INTO pet (id, microchip_number, name, species, breed)
VALUES (1, 'W14-SEED-001', 'Seed Pet', 'Rabbit', 'Holland Lop');

INSERT INTO vet_visit (id, pet_id, owner_id, visit_at, visit_type, notes, fee)
VALUES (1, 1, 1, '2026-12-01 09:00:00', 'Seed examination', 'Disposable fixture', 100.00);

-- SUCCESS: one intake creates a pet, its new owner, and its first visit atomically.
-- Before: no row with W14-SUCCESS-001 or w14-success@example.test.
SELECT COUNT(*) AS success_pet_before
FROM pet
WHERE microchip_number = 'W14-SUCCESS-001';
SELECT COUNT(*) AS success_owner_before
FROM pet_owner
WHERE email = 'w14-success@example.test';

START TRANSACTION;
INSERT INTO pet (microchip_number, name, species, breed)
VALUES ('W14-SUCCESS-001', 'Success Pet', 'Cat', 'Domestic Shorthair');
SET @success_pet_id = LAST_INSERT_ID();

INSERT INTO pet_owner (full_name, email, phone)
VALUES ('Success Owner', 'w14-success@example.test', NULL);
SET @success_owner_id = LAST_INSERT_ID();

INSERT INTO vet_visit (pet_id, owner_id, visit_at, visit_type, notes, fee)
VALUES (@success_pet_id, @success_owner_id, '2026-12-07 10:00:00', 'Initial examination',
        'Committed Week 14 intake', 250.00);
SET @success_visit_id = LAST_INSERT_ID();
SELECT @success_pet_id AS pending_pet_id, @success_owner_id AS pending_owner_id,
       @success_visit_id AS pending_visit_id;
COMMIT;

-- Expected committed state: one matching pet, owner, and visit.
SELECT p.id AS pet_id, p.microchip_number, p.name AS pet_name,
       o.id AS owner_id, o.email, v.id AS visit_id, v.visit_type, v.fee
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.microchip_number = 'W14-SUCCESS-001';

-- FAILURE: a pet insert succeeds inside the transaction, then the duplicate seeded email
-- raises MySQL error 1062. The handler rolls back the complete transaction.
SELECT COUNT(*) AS failure_pet_before
FROM pet
WHERE microchip_number = 'W14-FAIL-001';
SELECT COUNT(*) AS seeded_owner_before
FROM pet_owner
WHERE email = 'w14-seed@example.test';

DROP PROCEDURE IF EXISTS week14_controlled_failure;
DELIMITER //
CREATE PROCEDURE week14_controlled_failure()
BEGIN
  DECLARE duplicate_email_detected BOOLEAN DEFAULT FALSE;

  START TRANSACTION;
  INSERT INTO pet (microchip_number, name, species, breed)
  VALUES ('W14-FAIL-001', 'Rollback Pet', 'Dog', 'Beagle');

  BEGIN
    DECLARE CONTINUE HANDLER FOR 1062 SET duplicate_email_detected = TRUE;
    INSERT INTO pet_owner (full_name, email, phone)
    VALUES ('Duplicate Owner', 'w14-seed@example.test', NULL);
  END;

  IF duplicate_email_detected THEN
    ROLLBACK;
    SELECT 'EXPECTED: duplicate owner email raised 1062; full transaction rolled back' AS failure_result;
  ELSE
    COMMIT;
    SELECT 'UNEXPECTED: duplicate email was not rejected' AS failure_result;
  END IF;
END//
DELIMITER ;

CALL week14_controlled_failure();
DROP PROCEDURE week14_controlled_failure;

-- Expected after-state: failure pet = 0, seeded owner = 1, failure visit = 0.
SELECT COUNT(*) AS failure_pet_after
FROM pet
WHERE microchip_number = 'W14-FAIL-001';
SELECT COUNT(*) AS seeded_owner_after
FROM pet_owner
WHERE email = 'w14-seed@example.test';
SELECT COUNT(*) AS failure_visit_after
FROM vet_visit AS v
JOIN pet AS p ON p.id = v.pet_id
WHERE p.microchip_number = 'W14-FAIL-001';

-- SAVEPOINT: the first update is before the savepoint; the second is after it.
-- Rollback to the savepoint preserves the pet-name update but undoes the phone update.
SELECT id, name FROM pet WHERE id = 1;
SELECT id, phone FROM pet_owner WHERE id = 1;

START TRANSACTION;
UPDATE pet SET name = 'Seed Pet Before Savepoint' WHERE id = 1;
SELECT ROW_COUNT() AS pet_rows_changed;
SAVEPOINT after_pet_update;
UPDATE pet_owner SET phone = '09179999999' WHERE id = 1;
SELECT ROW_COUNT() AS owner_rows_changed;

SELECT p.id, p.name, o.phone
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.id = 1;

ROLLBACK TO SAVEPOINT after_pet_update;
-- Expected while transaction remains active: changed pet name, original owner phone.
SELECT p.id, p.name, o.phone
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.id = 1;

ROLLBACK;
-- Expected final state: original seed pet name and phone restored.
SELECT p.id, p.name, o.phone
FROM pet AS p
JOIN vet_visit AS v ON v.pet_id = p.id
JOIN pet_owner AS o ON o.id = v.owner_id
WHERE p.id = 1;
