-- INFOMAN1 Week 17 — Fictional Seed Data (release/seed.sql)
-- Run AFTER schema.sql on an empty database.
-- All data is fictional; emails use .example.test; microchips use W17- prefix.

USE webdev2_week17_release;

-- ============================================================================
-- app_user (password hashes are BCrypt placeholders; real hashes set at runtime via bootstrap)
-- ============================================================================
-- Password for both: 'Week17TestPass123!' (12+ chars, set via APP_READER_PASSWORD / APP_MANAGER_PASSWORD env vars)
-- The LocalAccountBootstrap component creates/updates these on startup if missing.
INSERT INTO app_user (id, username, password_hash, user_role) VALUES
  (1, 'week17-reader', '$2a$10$REPLACE_WITH_BCRYPT_HASH_AT_RUNTIME', 'READER'),
  (2, 'week17-manager', '$2a$10$REPLACE_WITH_BCRYPT_HASH_AT_RUNTIME', 'MANAGER');

-- ============================================================================
-- pet_owner
-- ============================================================================
INSERT INTO pet_owner (id, full_name, email, phone) VALUES
  (1, 'Mika Santos', 'mika.santos@example.test', '09170000001'),
  (2, 'Rafael Lim', 'rafael.lim@example.test', NULL),
  (3, 'Nina Reyes', 'nina.reyes@example.test', '09170000003');

-- ============================================================================
-- pet
-- ============================================================================
INSERT INTO pet (id, microchip_number, name, species, breed) VALUES
  (1, 'W17-CHIP-001', 'Clover', 'Rabbit', 'Holland Lop'),
  (2, 'W17-CHIP-002', 'Milo', 'Cat', 'Domestic Shorthair'),
  (3, 'W17-CHIP-003', 'Scout', 'Dog', 'Beagle'),
  (4, 'W17-CHIP-004', 'Poppy', 'Rabbit', 'Lionhead');

-- ============================================================================
-- vet_visit
-- ============================================================================
INSERT INTO vet_visit (id, pet_id, owner_id, visit_at, visit_type, notes, fee) VALUES
  (1, 1, 1, '2026-11-18 09:00:00', 'Annual examination', 'Routine checkup', 650.00),
  (2, 1, 1, '2026-11-20 10:30:00', 'Vaccination', 'Booster dose', 450.00),
  (3, 2, 2, '2026-11-20 13:15:00', 'Wellness examination', NULL, 700.00),
  (4, 3, 3, '2026-11-28 15:00:00', 'Ear examination', 'No follow-up required', 500.00);

-- ============================================================================
-- Verification queries (run after seed to confirm)
-- ============================================================================
-- SELECT 'pet' AS table_name, COUNT(*) AS rows FROM pet UNION ALL
-- SELECT 'pet_owner', COUNT(*) FROM pet_owner UNION ALL
-- SELECT 'vet_visit', COUNT(*) FROM vet_visit UNION ALL
-- SELECT 'app_user', COUNT(*) FROM app_user;
-- Expected: pet=4, pet_owner=3, vet_visit=4, app_user=2