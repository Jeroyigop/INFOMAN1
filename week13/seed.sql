USE week13;

INSERT INTO pet_owner (id, full_name, email, phone) VALUES
  (1, 'Mika Santos', 'mika.santos@example.test', '09170000001'),
  (2, 'Rafael Lim', 'rafael.lim@example.test', NULL),
  (3, 'Nina Reyes', 'nina.reyes@example.test', '09170000003');

INSERT INTO pet (id, microchip_number, name, species, breed) VALUES
  (1, 'W13-CHIP-001', 'Clover', 'Rabbit', 'Holland Lop'),
  (2, 'W13-CHIP-002', 'Milo', 'Cat', 'Domestic Shorthair'),
  (3, 'W13-CHIP-003', 'Scout', 'Dog', 'Beagle'),
  (4, 'W13-CHIP-004', 'Poppy', 'Rabbit', 'Lionhead');

INSERT INTO vet_visit (id, pet_id, owner_id, visit_at, visit_type, notes, fee) VALUES
  (1, 1, 1, '2026-11-18 09:00:00', 'Annual examination', 'Routine checkup', 650.00),
  (2, 1, 1, '2026-12-01 10:30:00', 'Vaccination', 'Booster dose', 450.00),
  (3, 2, 2, '2026-11-20 13:15:00', 'Wellness examination', NULL, 700.00),
  (4, 3, 3, '2026-11-28 15:00:00', 'Ear examination', 'No follow-up required', 500.00);
