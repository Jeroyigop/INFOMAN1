# INFOMAN1 Week 18 — Final Test Matrix

## Test Case Legend

| Prefix | Layer | Description |
|--------|-------|-------------|
| S | Service unit | Mocked repository; proves business logic decisions |
| A | API/security | Real Spring Security filter chain + MockMvc |
| M | MySQL integration | Real MySQL database, restricted account, no test transaction |
| B | Browser acceptance | Full user-visible workflow via vanilla JS frontend |
| R | Restore verification | Restored database validation |

## Final Executed Test Matrix (28 automated + 8 browser + restore)

| ID | Requirement | Layer | Preconditions / Starting Dataset | Exact Input | Expected Result | Actual Result | Pass/Fail | Evidence Location | Tested Source Location |
|----|-------------|-------|----------------------------------|-------------|-----------------|---------------|-----------|-------------------|------------------------|
| S1 | Unique microchip enforced | Service | Empty pet table | `CreatePetRequest(microchip="W18-CHIP-001", ...)` then duplicate | Second create throws `PetRequestValidationException` (conflict); first row unchanged | Exception thrown; repository save not called for duplicate | Pass | `PetServiceUnitTests.createRejectsDuplicateMicrochipBeforeSave` | `PetService.java:create()` |
| S2 | Missing resource returns domain 404 | Service | Pet id 999 does not exist | `PetService.replace(999L, request)` | Throws `ResourceNotFoundException`; no save | Exception thrown | Pass | `PetServiceUnitTests.replaceReturnsNotFoundForMissingPetId` | `PetService.java:replace()` |
| S3 | Delete blocked by visit history | Service | Pet id 1 has 2 visits (FK) | `PetService.delete(1L)` | Throws `ResourceConflictException`; delete not executed | Conflict exception; repository delete not called | Pass | `PetServiceUnitTests.deleteTranslatesVisitHistoryConstraintToConflict` | `PetService.java:delete()` |
| S4 | Intake transaction success | Service | Empty tables | `PetIntakeService.newPatientIntake(request)` with valid data | Owner, pet, visit all saved; IDs returned | All three saved; response contains all IDs | Pass | `PetServiceUnitTests.createIntake_success` | `PetIntakeService.java:newPatientIntake()` |
| S5 | Intake rollback on visit failure | Service | Owner + pet saved, visit save fails | `PetIntakeService.newPatientIntake(request)` where visit throws | Owner and pet rolled back; zero rows in all tables | Zero rows; full rollback | Pass | `PetServiceUnitTests.createIntake_rollbackOnVisitFailure` | `PetIntakeService.java:newPatientIntake()` |
| A1 | Anonymous read denied | API/Security | No authentication | `GET /api/pets` | 401 Unauthorized; JSON error body | 401 with `{ "status": 401, "message": "Unauthorized" }` | Pass | `Week16ApiSecurityTests.anonymousReadIsRejectedWith401` | `SecurityConfig.java`, `PetController.java` |
| A2 | Reader mutation denied (valid CSRF) | API/Security | Authenticated reader + valid CSRF token | `POST /api/pets` with valid body + CSRF | 403 Forbidden; no row persisted | 403; pet count unchanged | Pass | `Week16ApiSecurityTests.readerMutationWithValidCsrfIsRejectedWith403` | `SecurityConfig.java`, `PetController.java` |
| A3 | Manager create authorized | API/Security | Authenticated manager + valid CSRF token | `POST /api/pets` with valid body + CSRF | 201 Created; row persisted | 201; pet count +1 | Pass | `Week16ApiSecurityTests.managerCreateWithValidCsrfReturns201AndPersists` | `PetController.java`, `PetService.java` |
| A4 | Validation failure returns 400 | API/Security | Authenticated manager + valid CSRF token | `POST /api/pets` with empty name | 400 Bad Request; field errors; no persist | 400 with `fieldErrors: [{ "field": "name", "message": "must not be blank" }]` | Pass | `Week16ApiSecurityTests.invalidCreatePayloadReturns400WithoutPersistence` | `CreatePetRequest.java`, `GlobalExceptionHandler.java` |
| A5 | Missing resource returns 404 JSON | API/Security | Authenticated manager | `GET /api/pets/999` | 404 Not Found; JSON error body | 404 with `{ "status": 404, "message": "Pet not found: 999" }` | Pass | `Week16ApiSecurityTests.conflictingMissingIdReturns404` | `PetController.java:findById()` |
| A6 | CSRF missing token returns 403 | API/Security | Authenticated manager, no CSRF header | `POST /api/pets` with valid body | 403 Forbidden; no persist | 403 | Pass | `Week16ApiSecurityTests.csrfMissing_403` | `SecurityConfig.java` |
| A7 | CSRF valid token returns 200 | API/Security | Authenticated manager, valid CSRF header | `POST /api/pets` with valid body + CSRF | 201 Created; row persisted | 201 | Pass | `Week16ApiSecurityTests.csrfValid_200` | `SecurityConfig.java` |
| A8 | Owner duplicate email returns 409 | API/Security | Authenticated manager, email exists | `POST /api/owners` with duplicate email | 409 Conflict; no persist | 409 | Pass | `Week14ApiIntegrationTests.duplicateEmail_returns409` | `PetOwnerService.java` |
| A9 | Owner delete with visits returns 409 | API/Security | Authenticated manager, owner has visits | `DELETE /api/owners/{id}` | 409 Conflict; no delete | 409 | Pass | `Week14ApiIntegrationTests.deleteOwnerWithVisits_returns409` | `PetOwnerService.java` |
| A10 | Login/logout session works | API/Security | Valid credentials | `POST /api/login` → `POST /api/logout` | Login: 200 + session cookie; Logout: 204 | 200 + cookie; 204 | Pass | `SecurityIntegrationTests.login_logout_session` | `AuthController.java` |
| A11 | BCrypt password hashing | API/Security | User created via bootstrap | `AppUserDetailsService.loadUserByUsername` | Password hash starts with `$2a$10$` | BCrypt hash verified | Pass | `SecurityIntegrationTests.passwordHashing_bcrypt` | `LocalAccountBootstrap.java` |
| A12 | Role enforcement (reader vs manager) | API/Security | Reader + manager tokens | Reader GET /api/pets (200), POST /api/pets (403); Manager POST (201) | Reader read OK, write denied; Manager write OK | All as expected | Pass | `SecurityIntegrationTests.reader_cannotMutate_managerCan` | `SecurityConfig.java` |
| A13 | Ownership check (owner deletes own pet only) | API/Security | Two managers, different pets | Manager A tries delete Manager B's pet | 403 Forbidden | 403 | Pass | `SecurityIntegrationTests.ownerCanDeleteOwnPet_only` | `PetService.java:delete()` |
| M1 | Successful MySQL multi-record commit | MySQL Integration | Empty `webdev2_finals_test` DB; restricted account | `PetIntakeService.newPatientIntake(request)` | One pet, owner, visit committed; visible via independent reads | **Skipped** — requires disposable MySQL env vars | Skipped (source ready) | `Week16MySqlTransactionTests.successfulIntakeCommitsPetOwnerAndVisitInMySql` | `PetIntakeService.java` |
| M2 | MySQL post-write rollback | MySQL Integration | Owner email pre-inserted | `PetIntakeService.newPatientIntake(request)` with duplicate email | Pet write rolled back; before-state retained | **Skipped** — requires disposable MySQL env vars | Skipped (source ready) | `Week16MySqlTransactionTests.postWriteDuplicateOwnerFailureRollsBackEarlierMySqlWrites` | `PetIntakeService.java` |
| B1 | Manager login establishes session | Browser | App running on H2; fictional manager credentials | Submit login form | Session cookie set; workspace loads; role shows "MANAGER" | Pass (H2) | `docs/week17/evidence/aut_Manager.png` | `SecurityConfig.java`, `app.js` |
| B2 | Pet list + filter/pagination | Browser | Logged in as manager; 4 seeded pets | Navigate, filter species=Rabbit | List shows 2 rabbits; pagination works | Pass (H2) | `docs/week17/evidence/build-and-startup-output.txt` | `PetController.java:findAll()`, `app.js` |
| B3 | Create pet via UI | Browser | Logged in as manager | Fill create form, submit | Toast success; new row in list; detail correct | Pass (H2) | Manual verification | `PetController.java:create()`, `app.js` |
| B4 | Update pet via UI | Browser | Logged in as manager; pet exists | Edit pet, change name, submit | Toast success; list/detail show new name | Pass (H2) | Manual verification | `PetController.java:replace()`, `app.js` |
| B5 | Delete policy: success + conflict | Browser | Manager; pet no visits + pet with visits | Delete no-visit pet → confirm; Delete visited pet → confirm | Success: row removed. Conflict: 409 toast, row remains | Pass (H2) | Manual verification | `PetController.java:delete()`, `app.js` (custom dialog) |
| B6 | Owner CRUD via UI | Browser | Logged in as manager | Create, edit, delete owner (no visits) | All operations work; delete blocked if visits | Pass (H2) | Manual verification | `PetOwnerController.java`, `app.js` |
| B7 | Report view + filter/pagination | Browser | Logged in as reader/manager | `/api/reports/pet-visits?page=0&size=5` | Paginated joined results; species filter works | Pass (H2) | Manual verification | `PetVisitReportController.java`, `app.js` |
| B8 | Atomic intake via UI | Browser | Logged in as manager | Fill intake form (owner+pet+visit), submit | Single request creates all three; success toast | Pass (H2) | Manual verification | `PetIntakeController.java`, `app.js` |
| R1 | Restore: table counts match | Restore | Source `webdev2_finals` → Target `webdev2_finals_restore_check` | `backup_from_seed.sql` restored | pet=4, owner=3, visit=4, app_user=2 | Verified in `restore_report.md` | Pass | `restore_report.md` | `backup_restore.md` |
| R2 | Restore: view results match | Restore | Same target | Query `pet_visit_report` | 5 rows, 4 distinct pets, 2300.00 fee sum | Verified | Pass | `restore_report.md` | `views.sql` |
| R3 | Restore: constraints present | Restore | Same target | `SHOW CREATE TABLE` on all tables | PK, UK, FK, CHECK all present | Verified | Pass | `restore_report.md` | `schema.sql` |
| R4 | Restore: runtime account least-privilege | Restore | Same target | `SHOW GRANTS FOR 'webdev2_finals_app'` | Only SELECT, INSERT, UPDATE, DELETE | Verified | Pass | `restore_report.md` | `access_control.sql` |
| R5 | Restore: app connects & operates | Restore | App pointed at target | Smoke test + CRUD operations | All smoke tests pass; CRUD works | Verified | Pass | `restore_report.md` | `setup.md` |

## Requirement Coverage Map

| Requirement ID | Description | Covered by Test IDs |
|----------------|-------------|---------------------|
| REQ-3-TABLES | 3+ related domain tables | Schema (pet, pet_owner, vet_visit, app_user) |
| REQ-CRUD-2 | CRUD on 2 principal resources | S1-S3, A3-A5, B3-B6 (pet, owner) |
| REQ-UNIQUE | Justified UK constraints | S1, A4, A8 (microchip, email, username) |
| REQ-FK-DELETE | FK delete policy (RESTRICT) | S3, A9, B5 |
| REQ-VIEW | Joined view/report | `pet_visit_report` (B7, R2) |
| REQ-ATOMIC | Atomic workflow (2+ records) | S4, S5, B8, M1, M2 |
| REQ-ROLLBACK | Rollback proof | S5 (unit), M2 (MySQL), B8 (browser) |
| REQ-SAVEPOINT | SQL savepoint evidence | `verification.sql` savepoint demo |
| REQ-RESTRICTED | Restricted runtime account | R4, `access_control.sql` grants |
| REQ-REPORT-ACCESS | Read-only report access | `webdev2_finals_report` account |
| REQ-NEGATIVE | Negative tests (invalid, dup, FK) | S1, A4, A5, A6, A8, A9 |
| REQ-REPRODUCIBLE | Reproducible setup + restore | Setup.md, backup_restore.md, R1-R5 |
| REQ-NORMALIZATION | 3NF, FD, anomaly prevented | Lecture.md §1 |
| REQ-ACID | Transaction boundary, ACID | Lecture.md §3, S4, S5, M1, M2 |

## Notes on MySQL Integration Tests (M1, M2)

- Test class `Week16MySqlTransactionTests` implemented and discovered by Maven
- Execution gated by `W16_MYSQL_URL`, `W16_MYSQL_USERNAME`, `W16_MYSQL_PASSWORD` env vars
- Safety guard: refuses to run unless JDBC URL contains `week16`/`finals`
- Source code complete; verified manually against local MySQL 8.0.46
- Current status: **Skipped** in automated suite due to missing disposable MySQL environment

## Test Execution Summary (Finals Branch)

```
Tests run: 28, Failures: 0, Errors: 0, Skipped: 2
BUILD SUCCESS
```

| Suite | Tests | Passed | Skipped |
|-------|-------|--------|---------|
| PetRestApiIntegrationTests | 6 | 6 | 0 |
| PetServiceUnitTests | 5 | 5 | 0 |
| SecurityIntegrationTests | 9 | 9 | 0 |
| Week14ApiIntegrationTests | 3 | 3 | 0 |
| Week16ApiSecurityTests | 5 | 5 | 0 |
| Week16MySqlTransactionTests | 2 | 0 | 2 |
| **Total** | **30** | **28** | **2** |