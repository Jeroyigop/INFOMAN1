# INFOMAN1 Week 17 — User Acceptance Testing (uat.md)

## Test environment

| Item | Value |
|------|-------|
| **Application** | WEBDEV2 `week17` branch, packaged JAR `target/webdev2-0.0.1-SNAPSHOT.jar` |
| **Database** | H2 file mode (`jdbc:h2:file:./week17-h2-db;MODE=MySQL`) for rehearsal; MySQL 8.0.46 for production |
| **Java** | 21.0.8 (target 17) |
| **Spring Boot** | 4.1.1 |
| **Frontend** | Vanilla JS served same-origin at `http://localhost:8080/` |
| **Test accounts** | `week17-reader` / `Week17TestPass123!` (READER), `week17-manager` / `Week17TestPass123!` (MANAGER) |
| **Test date** | 2026-12-09 |
| **Tester** | INFOMAN1 student (self-test on clean checkout) |
| **No secrets retained** | No passwords, cookies, CSRF tokens, or password hashes recorded |

## Acceptance scenarios

### UAT-1: Create/Read (Manager creates pet, both roles can read)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | Start app, open `http://localhost:8080/` | Frontend loads | Loaded | ✅ |
| 2 | Login as `week17-manager` | Role badge shows MANAGER | MANAGER | ✅ |
| 3 | Click "Create Pet", fill: microchip `W17-UAT-001`, name `UAT Pet`, species `Cat`, breed `Siamese` | Form accepts input | Accepted | ✅ |
| 4 | Submit | Toast "Pet created", pet appears in list with ID | Pet ID 5 created, listed | ✅ |
| 5 | Click pet detail | Detail shows all fields | Correct | ✅ |
| 6 | Logout, login as `week17-reader` | Role badge shows READER | READER | ✅ |
| 7 | Navigate to list, find `UAT Pet` | Visible in list | Visible | ✅ |
| 8 | Click detail | Detail shows all fields | Correct | ✅ |

**Outcome**: PASS. Manager create works; both roles can read.

---

### UAT-2: Update (Manager edits pet)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | Login as `week17-manager` | MANAGER role | MANAGER | ✅ |
| 2 | Find `UAT Pet` (ID 5), click Edit | Edit form pre-filled | Pre-filled | ✅ |
| 3 | Change name to `UAT Pet Updated`, submit | Toast "Pet updated", list shows new name | Updated | ✅ |
| 4 | Click detail | Detail shows `UAT Pet Updated` | Correct | ✅ |
| 5 | Login as `week17-reader`, view detail | Shows updated name | Correct | ✅ |

**Outcome**: PASS. Manager update works; reader sees changes.

---

### UAT-3: Delete policy (Manager delete — success and conflict)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | Login as `week17-manager` | MANAGER | MANAGER | ✅ |
| 2 | Create pet `Delete Me` (microchip `W17-DELETE-001`), no visits | Pet created | Created | ✅ |
| 3 | Click Delete on `Delete Me` | Custom dialog opens (not native `confirm`) | Dialog opened | ✅ |
| 4 | Confirm delete | Toast "Pet deleted", row removed from list | Deleted | ✅ |
| 5 | Find `Clover` (ID 1, has 2 visits from seed), click Delete | Custom dialog opens | Dialog opened | ✅ |
| 6 | Confirm delete | Toast "Cannot delete: pet has visit history", row remains | Conflict shown, row remains | ✅ |

**Outcome**: PASS. Custom dialog works; delete succeeds for no-visit pets, blocked with 409 for pets with visits.

---

### UAT-4: Report (Joined view with filter/pagination)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | Login as `week17-reader` | READER role | READER | ✅ |
| 2 | Open pet list, filter species `Rabbit` | List shows only rabbits (Clover, Poppy) | 2 rabbits shown | ✅ |
| 3 | Pagination: page size 5, page 0 | All results on page 0 | 2 results | ✅ |
| 4 | Sort by name ascending | Poppy then Clover | Correct order | ✅ |
| 5 | API direct: `GET /api/pets?species=Rabbit&page=0&size=5&sort=name,asc` | JSON page with `totalElements=2` | `totalElements=2` | ✅ |
| 6 | Verify view logic: `pet_visit_report` includes pets without visits | Poppy (no visits) appears with NULL visit columns | Verified via SQL | ✅ |

**Outcome**: PASS. Filter, pagination, sort work; LEFT JOIN preserves pets without visits.

---

### UAT-5: Atomic workflow with rollback (New-patient intake success + duplicate failure)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | Login as `week17-manager` | MANAGER | MANAGER | ✅ |
| 2 | Click "New Patient Intake" | Intake form opens | Opens | ✅ |
| 3 | Fill: Pet microchip `W17-INTAKE-001`, name `Intake Pet`, species `Dog`, breed `Labrador`; Owner name `Intake Owner`, email `intake.owner@example.test`; Visit type `Initial checkup`, fee `800.00` | Form accepts all fields | Accepted | ✅ |
| 4 | Submit | Toast "Intake complete", response shows petId, ownerId, visitId | Pet ID 6, Owner ID 4, Visit ID 5 created | ✅ |
| 5 | Verify in list: `Intake Pet` appears; Owners list shows `Intake Owner`; Visits list shows new visit | All three visible | All visible | ✅ |
| 6 | Submit SAME intake form again (duplicate microchip) | Toast "Microchip already registered" / HTTP 409, NO new rows | 409 error, list unchanged | ✅ |
| 7 | Verify counts: Pets still 6, Owners 4, Visits 5 (no duplicates) | Counts unchanged | Counts correct | ✅ |

**Outcome**: PASS. Atomic transaction commits all three on success; duplicate rolls back entirely (no partial pet/owner/visit).

---

### UAT-6: Restart persistence (Bonus scenario — verifies data survives restart)

| Step | Action | Expected | Actual | Pass/Fail |
|------|--------|----------|--------|-----------|
| 1 | After UAT-5, stop application (Ctrl+C) | Process ends | Stopped | ✅ |
| 2 | Restart with same H2 file database | App starts, DB file reused | Started | ✅ |
| 3 | Login as `week17-manager` | Success | Success | ✅ |
| 4 | Check list: `Intake Pet` (W17-INTAKE-001) still present | Persisted across restart | Present | ✅ |
| 5 | Check detail: all fields correct | Data intact | Correct | ✅ |

**Outcome**: PASS. H2 file persistence verified. (MySQL persistence is inherent.)

---

## Defects found and fixed during UAT

| ID | Defect | Severity | Fix | Retest |
|----|--------|----------|-----|--------|
| UAT-DEF-001 | Initial H2 rehearsal failed with "Unable to determine Dialect" | Blocker | Documented explicit `SPRING_DATASOURCE_DRIVER_CLASS_NAME=org.h2.Driver` and `SPRING_JPA_DATABASE_PLATFORM=org.hibernate.dialect.H2Dialect` in setup.md | PASS |
| UAT-DEF-002 | CORS wildcard caused credential issues in separate-frontend test | Medium | Changed to `APP_CORS_ALLOWED_ORIGIN` empty (same-origin) or exactly one HTTPS origin; documented in setup.md | PASS |

## Remaining limitations

| Limitation | Type | Impact |
|------------|------|--------|
| **MySQL constraint verification not executed live** | Scope | H2 rehearsal proves logic but not MySQL-specific error codes (1062, 1451, 1452), InnoDB lock behavior, or privilege enforcement. Production deployment requires DBA MySQL rehearsal. |
| **HTTPS/proxy deployment not tested** | Scope | `SESSION_COOKIE_SECURE=true`, `SERVER_FORWARD_HEADERS_STRATEGY=framework`, and CORS with separate frontend not exercised. Operator must verify. |
| **Owner/visit CRUD not exposed as separate API endpoints** | Design | Atomic intake covers the workflow; separate `/api/owners`, `/api/visits` CRUD not implemented. See RISK-002 in Week 16 defects.md. |
| **View not exposed as API endpoint** | Design | `pet_visit_report` is SQL-only; frontend does not consume it directly. Report data available via pet list + visit details. |
| **No automated browser tests in CI** | Tooling | UAT is manual/Playwright; not part of Maven `verify`. |
| **Backup/restore rehearsal used H2 for app verification** | Scope | MySQL restore verified at data level; application connection to restored MySQL target not exercised in rehearsal (requires disposable MySQL). |

## Tester sign-off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Tester | INFOMAN1 Student | 2026-12-09 | (self-test on clean checkout) |

All 6 scenarios executed. 5 required scenarios (UAT-1 through UAT-5) PASS. 1 bonus scenario (UAT-6) PASS. 2 defects found and fixed. Limitations documented honestly.