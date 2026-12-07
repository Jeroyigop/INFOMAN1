-- Run as the authorized schema maintainer after Week 14 has created week14_lab.
-- The account running this CREATE becomes the view definer; it must retain base-table SELECT rights.
CREATE OR REPLACE
  SQL SECURITY DEFINER
VIEW week14_lab.pet_visit_report AS
SELECT
  p.id AS pet_id,
  p.name AS pet_name,
  p.species AS species,
  v.id AS visit_id,
  v.visit_at AS visit_at,
  v.visit_type AS visit_type,
  v.fee AS fee,
  o.full_name AS responsible_owner
FROM week14_lab.pet AS p
LEFT JOIN week14_lab.vet_visit AS v
  ON v.pet_id = p.id
LEFT JOIN week14_lab.pet_owner AS o
  ON o.id = v.owner_id;

SHOW CREATE VIEW week14_lab.pet_visit_report;
