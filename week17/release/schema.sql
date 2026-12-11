-- INFOMAN1 Week 17 — Reviewed Schema (release/schema.sql)
-- MySQL 8.0.46. Run as DBA on a NEW empty database.
-- Matches WEBDEV2 database/week17-mysql.sql and JPA entity mappings.

CREATE DATABASE IF NOT EXISTS webdev2_week17_release
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE webdev2_week17_release;

-- ============================================================================
-- TABLE: app_user (authentication bootstrap)
-- ============================================================================
CREATE TABLE app_user (
  id BIGINT NOT NULL AUTO_INCREMENT,
  username VARCHAR(64) NOT NULL,
  password_hash VARCHAR(100) NOT NULL,
  user_role VARCHAR(32) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_app_user_username UNIQUE (username)
) ENGINE=InnoDB;

-- ============================================================================
-- TABLE: pet
-- ============================================================================
CREATE TABLE pet (
  id BIGINT NOT NULL AUTO_INCREMENT,
  microchip_number VARCHAR(50) NOT NULL,
  name VARCHAR(100) NOT NULL,
  species VARCHAR(80) NOT NULL,
  breed VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_pet_microchip_number UNIQUE (microchip_number),
  CONSTRAINT chk_pet_microchip_nonblank CHECK (CHAR_LENGTH(TRIM(microchip_number)) > 0),
  CONSTRAINT chk_pet_name_nonblank CHECK (CHAR_LENGTH(TRIM(name)) > 0),
  CONSTRAINT chk_pet_species_nonblank CHECK (CHAR_LENGTH(TRIM(species)) > 0),
  CONSTRAINT chk_pet_breed_nonblank CHECK (CHAR_LENGTH(TRIM(breed)) > 0)
) ENGINE=InnoDB;

-- ============================================================================
-- TABLE: pet_owner
-- ============================================================================
CREATE TABLE pet_owner (
  id BIGINT NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(254) NOT NULL,
  phone VARCHAR(30) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_pet_owner_email UNIQUE (email),
  CONSTRAINT chk_pet_owner_name_nonblank CHECK (CHAR_LENGTH(TRIM(full_name)) > 0),
  CONSTRAINT chk_pet_owner_email_nonblank CHECK (CHAR_LENGTH(TRIM(email)) > 0)
) ENGINE=InnoDB;

-- ============================================================================
-- TABLE: vet_visit
-- ============================================================================
CREATE TABLE vet_visit (
  id BIGINT NOT NULL AUTO_INCREMENT,
  pet_id BIGINT NOT NULL,
  owner_id BIGINT NOT NULL,
  visit_at DATETIME(6) NOT NULL,
  visit_type VARCHAR(80) NOT NULL,
  notes VARCHAR(500) NULL,
  fee DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_vet_visit_pet FOREIGN KEY (pet_id) REFERENCES pet(id),
  CONSTRAINT fk_vet_visit_owner FOREIGN KEY (owner_id) REFERENCES pet_owner(id),
  CONSTRAINT chk_vet_visit_type_nonblank CHECK (CHAR_LENGTH(TRIM(visit_type)) > 0),
  CONSTRAINT chk_vet_visit_fee_nonnegative CHECK (fee >= 0)
) ENGINE=InnoDB;

-- ============================================================================
-- Execution order note
-- ============================================================================
-- 1. schema.sql (this file) — creates tables
-- 2. seed.sql — inserts fictional data
-- 3. views.sql — creates pet_visit_report view
-- 4. access_control.sql — creates runtime account and grants
-- Do not reorder. Seed uses fixed IDs; run only on empty schema.