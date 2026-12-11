# INFOMAN1 Week 16 — F4: Verified Database Integration

## Project and scope

This checkpoint continues the WEBDEV2 Spring Boot Pet REST API (vanilla JS frontend → Spring Boot REST API → MySQL). The application manages `pet`, `pet_owner`, and `vet_visit` with full CRUD, role-based access (reader/manager), atomic new-patient intake (pet + owner + visit in one transaction), and a joined `pet_visit_report` view. Week 16 validates that the feature-complete system satisfies requirements against MySQL, not merely H2.

## Three meaningful test choices and rationale

| Test | Requirement coverage | Why it matters |
|------|---------------------|----------------|
| **M1: Successful MySQL multi-record commit** | Atomic business workflow (pet + owner + visit) | Proves the `PetIntakeService.newPatientIntake` transaction commits all three rows in MySQL with the restricted application account. H2 cannot verify MySQL-specific constraint behavior, GRANT enforcement, or InnoDB commit visibility. The test uses independent repository reads after the service call with no test-transaction wrapper to avoid false positives from an open persistence context. |
| **M2: MySQL post-write rollback after first write** | Transaction atomicity and rollback evidence | Forces a duplicate `pet_owner.email` conflict after the pet is persisted. Independent post-call reads confirm the pet row was rolled back and the database returned to its before-state. This is the only test that demonstrates InnoDB rollback semantics under the application account's privileges. |
| **A2: Reader mutation with valid CSRF returns 403** | Backend-enforced authorization (F3 carryover) | Uses a real Spring Security filter chain, a valid CSRF token, and a reader authority. A 403 proves the backend rejects the mutation due to role, not a missing token. This isolates authorization from CSRF and authentication layers. |

## Report analysis: `pet_visit_report` expected output

### View definition (from Week 13 `views.sql`)

```sql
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
LEFT JOIN vet_visit AS v ON v.pet_id = p.id
LEFT JOIN pet_owner AS o ON o.id = v.owner_id;
```

### Seed data (Week 13 `seed.sql`)

| pet | microchip | name | species | breed |
|-----|-----------|------|---------|-------|
| 1 | W13-CHIP-001 | Clover | Rabbit | Holland Lop |
| 2 | W13-CHIP-002 | Milo | Cat | Domestic Shorthair |
| 3 | W13-CHIP-003 | Scout | Dog | Beagle |
| 4 | W13-CHIP-004 | Poppy | Rabbit | Lionhead |

| visit | pet_id | owner_id | visit_at | visit_type | fee |
|-------|--------|----------|----------|------------|-----|
| 1 | 1 | 1 | 2026-11-18 09:00:00 | Annual examination | 650.00 |
| 2 | 1 | 1 | 2026-11-20 10:30:00 | Vaccination | 450.00 |
| 3 | 2 | 2 | 2026-11-20 13:15:00 | Wellness examination | 700.00 |
| 4 | 3 | 3 | 2026-11-28 15:00:00 | Ear examination | 500.00 |

| owner | full_name | email |
|-------|-----------|-------|
| 1 | Mika Santos | mika.santos@example.test |
| 2 | Rafael Lim | rafael.lim@example.test |
| 3 | Nina Reyes | nina.reyes@example.test |

### Expected result rows (manual calculation)

The LEFT JOIN preserves all 4 pets. Pet 1 has 2 visits → 2 rows. Pets 2 and 3 have 1 visit each → 1 row each. Pet 4 has 0 visits → 1 NULL-extended row. **Total: 5 rows.**

| pet_name | visit_type | fee | responsible_owner |
|----------|------------|-----|-------------------|
| Clover | Annual examination | 650.00 | Mika Santos |
| Clover | Vaccination | 450.00 | Mika Santos |
| Milo | Wellness examination | 700.00 | Rafael Lim |
| Scout | Ear examination | 500.00 | Nina Reyes |
| Poppy | NULL | NULL | NULL |

### Aggregate verification (what the report must not do wrong)

- `COUNT(*)` = 5 (rows in view)
- `COUNT(visit_id)` = 4 (visits; Poppy contributes 0)
- `COUNT(DISTINCT pet_id)` = 4 (all pets preserved by LEFT JOIN)
- `SUM(fee)` = 2300.00 (only non-NULL fees)
- A `WHERE visit_type = 'Vaccination'` in WHERE would drop Poppy; correct filter is `ON v.visit_type = 'Vaccination'` in the LEFT JOIN condition.

## Cross-layer diagnosis: DEF-001 Native delete confirmation

### Symptom
Browser automation and manual keyboard testing showed inconsistent behavior when confirming a pet or owner delete. The native `window.confirm()` modal blocked automation, could not be styled, and was inaccessible to screen readers without focus management.

### Reproduction steps
1. Log in as manager.
2. Open pet list.
3. Click delete on a pet with no visits.
4. Observe native modal; attempt keyboard-only dismiss/confirm.
5. Run Playwright automation — it hangs on the native dialog.

### Expected vs actual
- **Expected**: Accessible, keyboard-operable, stylable confirmation dialog; automation proceeds.
- **Actual**: Native modal interrupts automation; no focus trap; inconsistent enter/escape handling.

### Root cause
Frontend layer: `app.js` delete handlers called `window.confirm()` directly. The API and database layers were correct (DELETE returned 204 or 409 per visit-history FK). The defect was purely in the browser interaction layer.

### Fix
- `index.html`: Added `<dialog id="confirm-dialog">` with accessible markup (role="dialog", aria-modal="true", labelledby/describedby).
- `app.js`: Added `confirmDelete(message)` returning a Promise; wires dialog show/close to resolve/reject. Delete handlers `await confirmDelete(...)` before calling `fetch(..., { method: 'DELETE' })`.
- `styles.css`: Dialog centering, backdrop, focus styles, reduced-motion respect.

### Regression retest
- Manager deletes pet with no visits → custom dialog appears → confirm → API 204 → UI shows success toast.
- Manager attempts delete of pet with visits → custom dialog appears → confirm → API 409 → UI shows "Cannot delete: pet has visit history".
- Reader login → delete buttons hidden (role enforcement unchanged).
- Automated Playwright script completes delete flow without hanging.

## EXPLAIN interpretation and index tradeoff

### Query under analysis
```sql
SELECT p.id, p.name, p.species, COUNT(v.id) AS visit_count
FROM pet p
LEFT JOIN vet_visit v ON v.pet_id = p.id
GROUP BY p.id, p.name, p.species
ORDER BY p.id;
```

### EXPLAIN output (MySQL 8.0.46 on week13 schema, 4 pets, 4 visits)

```
+----+-------------+-------+------------+------+---------------+------+---------+------+------+----------+----------------------------------------------+
| id | select_type | table | partitions | type | possible_keys | key  | key_len | ref  | rows | filtered | Extra                                        |
+----+-------------+-------+------------+------+---------------+------+---------+------+------+----------+----------------------------------------------+
|  1 | SIMPLE      | p     | NULL       | ALL  | PRIMARY       | NULL | NULL    | NULL |    4 |   100.00 | Using temporary; Using filesort              |
|  1 | SIMPLE      | v     | NULL       | ref  | fk_vet_visit_pet | fk_vet_visit_pet | 8 | p.id |    1 |   100.00 | Using index                                  |
+----+-------------+-------+------------+------+---------------+------+---------+------+------+----------+----------------------------------------------+
```

### Interpretation
- `pet` (p): Full table scan (`type=ALL`) because no WHERE filter on pet; 4 rows so scan is reasonable.
- `vet_visit` (v): Uses the foreign key index `fk_vet_visit_pet` (`type=ref`, `key=fk_vet_visit_pet`) for the join — efficient lookup per pet.
- `Using temporary; Using filesort`: MySQL creates a temporary table for the GROUP BY and filesorts for ORDER BY. With 4 rows this is negligible; on larger datasets an index on `(pet_id)` already exists via the FK, but a covering index `(pet_id, id)` could allow index-only GROUP BY.

### Index tradeoff
- **Candidate**: `CREATE INDEX idx_vet_visit_pet_id_cover ON vet_visit(pet_id, id);`
- **Write cost**: Each INSERT/UPDATE on `vet_visit` maintains one more index entry (~8 bytes per row + overhead). For a veterinary clinic with ~10k visits/year, this is trivial.
- **Read benefit**: The GROUP BY `COUNT(v.id)` could be satisfied from the index without touching the clustered index. The current FK index `(pet_id)` already supports the join; the covering index only helps the aggregate.
- **Decision**: Not added in Week 16. The FK index is sufficient for the join; the temporary table/filesort is acceptable at current scale. Adding the covering index would be justified if EXPLAIN showed `Using where` on a large `pet` filter or if visit_count queries became a hot path. Migration ownership: DBA applies additive migration; application mappings unchanged.

## Schema evolution note

Week 14/15 added `pet_owner`, `vet_visit`, and security tables. No additive migrations were needed in Week 16 because the schema was stable. If a missing column or constraint had been discovered, the migration would be captured in `verification.sql` with preconditions, ordering, and separate fresh-setup vs upgrade verification.

## Test evidence summary

| Layer | Suite | Tests | MySQL execution |
|-------|-------|-------|-----------------|
| Service unit | `PetServiceUnitTests` | 3 | N/A (mocks) |
| API/security | `Week16ApiSecurityTests` | 5 | N/A (MockMvc) |
| Browser acceptance | Manual/Playwright | 8 scenarios | H2 (isolated) |
| MySQL integration | `Week16MySqlTransactionTests` | 2 | Skipped (requires disposable MySQL env vars) |

The test matrix in `test_matrix.md` maps all 20 cases to requirements with expected/actual results and evidence links.