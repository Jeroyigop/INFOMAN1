# INFOMAN1 Week 18 — Final Lecture: Design, Transactions, Privileges, Individual Account

## 1. Relational Design & Normalization Defense (25 pts)

### ERD & Cardinalities

```
PET_OWNER (1) ──────< VET_VISIT (>1) ──────> (1) PET
     │                                       │
     │                                       │
     └──────────────< RESPONSIBLE_FOR >──────┘
```

| Table | PK | FK | UK | CHECK | Cardinality |
|-------|----|----|----|-------|-------------|
| `pet_owner` | `id` | — | `email` | `full_name≠''`, `email≠''` | 1 owner → 0..N visits |
| `pet` | `id` | — | `microchip_number` | `microchip≠''`, `name≠''`, `species≠''`, `breed≠''` | 1 pet → 0..N visits |
| `vet_visit` | `id` | `pet_id`, `owner_id` | — | `visit_type≠''`, `fee≥0` | N visits → 1 pet, 1 owner |

### Functional Dependency & Normalization

**FD**: `pet_owner.id → full_name, email, phone` (PK determines all non-key attributes)
**FD**: `pet_owner.email → id, full_name, phone` (UK also determines all — candidate key)

**Normalization to 3NF**:
- **1NF**: Atomic values — no repeating groups (each visit is a separate row)
- **2NF**: No partial dependencies — all non-key attributes depend on whole PK (`id`)
- **3NF**: No transitive dependencies — `email` is a candidate key; no non-key depends on another non-key

**Anomaly Prevented**: If `full_name`, `email`, `phone` were duplicated in every `vet_visit` row, correcting one phone number would require updating multiple visits and risk inconsistency. Keeping owner facts once in `pet_owner` eliminates this update anomaly.

### Deletion Policy (RESTRICT)

- `vet_visit.pet_id` → `pet.id` (ON DELETE RESTRICT)
- `vet_visit.owner_id` → `pet_owner.id` (ON DELETE RESTRICT)

**Rationale**: A pet with medical history must not be deletable. The FK constraint enforces this at the database level; the application translates the 1451 error to HTTP 409 with message "Cannot delete: pet has visit history". This is **not** CASCADE — history is preserved for audit/medical integrity.

---

## 2. Report & View Interpretation (20 pts)

### View Definition (`pet_visit_report`)

```sql
CREATE OR REPLACE SQL SECURITY INVOKER VIEW pet_visit_report AS
SELECT
  p.id AS pet_id,
  p.microchip_number,
  p.name AS pet_name,
  p.species,
  p.breed,
  v.id AS visit_id,
  v.visit_at,
  v.visit_type,
  v.fee,
  o.id AS responsible_owner_id,
  o.full_name AS responsible_owner,
  o.email AS owner_email
FROM pet AS p
LEFT JOIN vet_visit AS v ON v.pet_id = p.id
LEFT JOIN pet_owner AS o ON o.id = v.owner_id;
```

### Seed Data → Actual Results (Verified)

| pet_id | pet_name | visit_type | fee | responsible_owner |
|--------|----------|------------|-----|-------------------|
| 1 | Clover | Annual examination | 650.00 | Mika Santos |
| 1 | Clover | Vaccination | 450.00 | Mika Santos |
| 2 | Milo | Wellness examination | 700.00 | Rafael Lim |
| 3 | Scout | Ear examination | 500.00 | Nina Reyes |
| 4 | Poppy | NULL | NULL | NULL |

**Aggregates (manual calculation verified)**:
- `COUNT(*) = 5` (rows in view)
- `COUNT(DISTINCT pet_id) = 4` (all pets preserved by LEFT JOIN)
- `COUNT(visit_id) = 4` (visits; Poppy contributes 0)
- `SUM(fee) = 2300.00` (only non-NULL fees)

### Live Update Demonstration

```sql
-- Base change
UPDATE vet_visit SET fee = 651.00 WHERE id = 1;
SELECT fee FROM pet_visit_report WHERE visit_id = 1;  -- Returns 651.00

-- Rollback
UPDATE vet_visit SET fee = 650.00 WHERE id = 1;
SELECT fee FROM pet_visit_report WHERE visit_id = 1;  -- Returns 650.00
```

**Key point**: View is not materialized — `SQL SECURITY INVOKER` means it runs with caller's privileges and reflects committed base data instantly. No refresh needed.

### Join Cardinality Reasoning

- `LEFT JOIN vet_visit` preserves pets without visits (Poppy → 1 NULL-extended row)
- `LEFT JOIN pet_owner` on `v.owner_id` preserves visits even if owner deleted (not possible with RESTRICT, but logically correct)
- **Filter in ON vs WHERE**: `WHERE v.visit_type = 'Vaccination'` would drop Poppy (INNER JOIN effect); correct is `ON v.visit_type = 'Vaccination'` in the LEFT JOIN condition.

---

## 3. ACID, Transaction & Concurrency Reasoning (25 pts)

### Atomic Workflow: New Patient Intake

**Endpoint**: `POST /api/intake` (DTO: owner + pet + visit)
**Service**: `PetIntakeService.newPatientIntake()` annotated `@Transactional`

```java
@Transactional
public PetIntakeResponse newPatientIntake(PetIntakeRequest req) {
    PetOwner owner = petOwnerRepository.save(new PetOwner(...));
    Pet pet = petRepository.save(new Pet(..., owner));
    VetVisit visit = vetVisitRepository.save(new VetVisit(..., pet, owner));
    return mapper.toResponse(owner, pet, visit);
}
```

**Transaction Boundary**: Single `@Transactional` on service method — spans all three `repository.save()` calls. Default isolation: `READ_COMMITTED`. Propagation: `REQUIRED`.

### Success Path (Verified)

1. `INSERT INTO pet_owner ...` → owner row
2. `INSERT INTO pet ...` → pet row (FK to owner)
3. `INSERT INTO vet_visit ...` → visit row (FK to pet + owner)
4. **COMMIT** — all three visible to new connections

### Failure Path: Post-Write Rollback (Verified)

**Scenario**: Duplicate `pet_owner.email` on second intake attempt

```sql
-- Transaction start (implicit)
INSERT INTO pet_owner ...;          -- Succeeds (new email)
INSERT INTO pet ...;                -- Succeeds (new microchip)
INSERT INTO pet_owner ...;          -- FAILS: Duplicate entry 'email' for key 'uk_pet_owner_email'
-- Transaction rollback (implicit)
```

**Verification**: After failure, independent `SELECT COUNT(*)` on all three tables shows **zero new rows** — the pet and first owner insert were fully rolled back. No partial persistence.

### Savepoint Evidence (SQL-Level)

```sql
START TRANSACTION;
SAVEPOINT before_pet;
INSERT INTO pet ...;                 -- First mutation
SAVEPOINT before_owner;
INSERT INTO pet_owner ...;           -- Second mutation (fails)
ROLLBACK TO SAVEPOINT before_pet;    -- Partial rollback to before_pet
-- Pet insert undone; transaction still open
COMMIT;                              -- Or ROLLBACK for full rollback
```

**Distinction**:
- **Partial rollback (savepoint)**: Undoes to a named point; transaction continues
- **Full rollback**: Undoes entire transaction; connection returns to pre-transaction state
- Our application uses **full rollback** (exception triggers `@Transactional` rollback) — simpler, matches business requirement "all or nothing"

### Concurrency Protection

- **Isolation**: `READ_COMMITTED` (MySQL default) — no dirty reads
- **Optimistic locking**: `@Version` on `Pet` and `PetOwner` entities — prevents lost updates on concurrent edits
- **Intake is insert-only** — no lost-update risk for the atomic workflow
- **FK constraints** — serialize dependent inserts naturally

---

## 4. Privilege, Integration & Recovery Rationale (20 pts)

### Database Identities (Separation of Concerns)

| Account | Purpose | Privileges | Source |
|---------|---------|------------|--------|
| `root` / DBA | Schema installation only | ALL on target DB | Manual |
| `webdev2_week17_app` | **Runtime application** | SELECT, INSERT, UPDATE, DELETE | `access_control.sql` |
| `webdev2_week17_backup` | `mysqldump --single-transaction` | SELECT, LOCK TABLES, SHOW VIEW, PROCESS | `access_control.sql` |
| `webdev2_week17_restore` | `mysql < backup.sql` | SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP, INDEX, LOCK TABLES | `access_control.sql` |

**Critical**: Runtime account **cannot** CREATE, ALTER, DROP, TRUNCATE, GRANT. `ddl-auto=validate` ensures Hibernate only checks schema at startup.

### Safe Denied Operations (Demonstrated)

```sql
-- As runtime account webdev2_week17_app:
CREATE TABLE test (id INT);                    -- ERROR 1142: CREATE denied
ALTER TABLE pet ADD COLUMN foo VARCHAR(10);    -- ERROR 1142: ALTER denied
DROP TABLE pet;                                -- ERROR 1142: DROP denied
GRANT SELECT ON ... TO ...;                    -- ERROR 1142: GRANT denied
SELECT * FROM mysql.user;                      -- ERROR 1142: mysql schema access denied
```

### View Privilege Model

- `pet_visit_report` defined with `SQL SECURITY INVOKER`
- Runtime account has `SELECT` on base tables (`pet`, `vet_visit`, `pet_owner`)
- Therefore runtime account **can** `SELECT` from view — privileges evaluated per-invocation
- No `DEFINER` privilege escalation (view runs as caller, not creator)

### Restore Verification (From Week 17 `restore_report.md`)

| Check | Result |
|-------|--------|
| Source `webdev2_week17_release` → Target `webdev2_week17_restore_check` (different DB) | ✅ No overwrite |
| Table counts match (pet=4, owner=3, visit=4, app_user=2) | ✅ |
| View results match (5 rows, 4 distinct pets, 2300.00 fee sum) | ✅ |
| Constraints present (PK, UK, FK, CHECK) | ✅ |
| Runtime account least-privilege on target | ✅ |
| Application connects and operates on restore target | ✅ |
| View DEFINER fixed by post-restore `views.sql` re-execution | ✅ |

### Backup Procedure (Deterministic)

```bash
# Source database
mysqldump -u webdev2_week17_backup -p \
  --single-transaction \
  --no-tablespaces \
  --no-create-db \
  webdev2_week17_release > backup.sql

# Inspect: no CREATE DATABASE/USE, note DEFINER
# Target: new empty DB + runtime account grants + restore + recreate view
```

---

## 5. Individual Technical Communication (10 pts)

### My Contribution

| Area | Files | Description |
|------|-------|-------------|
| **Frontend** | `static/index.html`, `static/app.js`, `static/styles.css` | Vanilla JS ES modules; fetch with `credentials: 'include'`; CSRF header from meta tag; pagination, filter, error/loading/empty states; custom accessible `<dialog>` for delete confirmation |
| **API Layer** | `PetController`, `PetOwnerController`, `VetVisitController`, `PetIntakeController` | REST endpoints, DTOs, validation, pagination, sorting |
| **Service Layer** | `PetService`, `PetOwnerService`, `VetVisitService`, `PetIntakeService` | Business logic, transaction boundaries, mapping |
| **Repository** | `PetRepository`, `PetOwnerRepository`, `VetVisitRepository`, `AppUserRepository` | Spring Data JPA, custom queries (`findBySpeciesIgnoreCase`) |
| **Security** | `SecurityConfig`, `AppUserDetailsService`, `LocalAccountBootstrap`, `CsrfController` | BCrypt, session login/logout, roles (READER/MANAGER), `@PreAuthorize`, CSRF double-submit |
| **Database** | `database/week13-schema.sql`, `week14-migrations`, `week15-security.sql`, `week16-mysql.sql`, `week17-mysql.sql` | Schema, seed, views, grants, migrations |
| **Tests** | 6 test classes, 28 tests | Integration (MockMvc + H2), unit (mocked), security (real filter chain), MySQL transaction (gated) |
| **Packaging** | `pom.xml`, Maven wrapper | `clean verify` → executable JAR |

### Design Tradeoff: Session + CSRF Cookie vs JWT

**Chosen**: Session-based auth with `JSESSIONID` (HttpOnly, Secure, SameSite=Strict) + CSRF cookie (`XSRF-TOKEN`) + header validation (`X-XSRF-TOKEN`)

**Why**:
- Simpler revocation (server-side session invalidation on logout)
- Native browser cookie handling
- CSRF protection built into Spring Security filter chain
- No token storage in localStorage (XSS-safe)

**Tradeoff**: Requires sticky sessions / shared session store (Spring Session + Redis) for horizontal scaling. Accepted for this scope.

### Root-Cause Diagnosis: MockMvc Session Propagation

**Symptom**: Intermittent 403 on valid POST after login in integration tests.

**Investigation**:
- Test used `MockMvc` without `SecurityMockMvcConfigurers.springSecurity()`
- Session cookie not propagated between requests
- `SecurityContext` not maintained across test requests

**Fix**:
```java
mockMvc = MockMvcBuilders
    .webAppContextSetup(context)
    .apply(springSecurity())  // Added this
    .build();
```

**Verification**: All security tests now pass deterministically. Session persists across login → CSRF → mutate sequence.

### Known Limitations (Honest Disclosure)

1. **H2 ≠ MySQL**: `MODE=MySQL` rehearsal doesn't guarantee MySQL-specific behavior (error codes 1062/1451/1452, InnoDB locks, optimizer).
2. **MySQL transaction tests skipped in CI**: Require disposable MySQL credentials; verified manually only.
3. **No horizontal scaling**: In-memory sessions; would need Spring Session + Redis.
4. **No API versioning**: Breaking changes need new endpoints.
5. **Same-origin frontend only**: Split deployment needs CORS + `SameSite=None; Secure`.
6. **No contract/load/accessibility tests**: Functional scope only.
7. **Owner/visit CRUD secondary**: Atomic intake is principal workflow; separate CRUD exists but not primary.

---

## Video Timestamp References

| Topic | Video Time | Lecture Section |
|-------|------------|-----------------|
| ERD, FK, FD, 3NF, deletion policy | 0:30–3:00 | §1 |
| View definition, execute, aggregates, live update | 8:00–12:00 | §2 |
| Intake transaction success, failure, savepoint, concurrency | 12:00–17:00 | §3 |
| Runtime account, denied ops, view privileges, restore | 17:00–21:00 | §4 |
| Contribution, tradeoff, diagnosis, limitations | 25:00–28:00 | §5 |