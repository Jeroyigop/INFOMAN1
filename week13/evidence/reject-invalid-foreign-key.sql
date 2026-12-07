USE week13;

-- Expected: a foreign-key error for the nonexistent pet_id.
INSERT INTO vet_visit (pet_id, owner_id, visit_at, visit_type, fee)
VALUES (9223372036854775807, 1, '2026-12-02 09:00:00', 'Invalid FK test', 10.00);
