USE week13;

-- Expected: ERROR 1062, duplicate value for uq_pet_microchip.
INSERT INTO pet (microchip_number, name, species, breed)
VALUES ('W13-CHIP-001', 'Duplicate Chip Test', 'Rabbit', 'Mixed');
