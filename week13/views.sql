USE week13;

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
