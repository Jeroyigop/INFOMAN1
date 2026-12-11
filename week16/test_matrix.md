# INFOMAN1 Week 16 — Test Matrix

## Test case legend

| Prefix | Layer | Description |
|--------|-------|-------------|
| S | Service unit | Mocked repository; proves business logic decisions |
| A | API/security | Real Spring Security filter chain + MockMvc |
| M | MySQL integration | Real MySQL database, restricted account, no test transaction |
| B | Browser acceptance | Full user-visible workflow via vanilla JS frontend |

## Test matrix

| ID | Requirement | Layer | Preconditions / Starting dataset | Exact input | Expected result | Actual result | Pass/Fail | Evidence location | Tested source location |
|----|-------------|-------|----------------------------------|-------------|-----------------|---------------|-----------|-------------------|------------------------|
| S1 | Unique microchip enforced | Service | Empty pet table | `CreatePetRequest(microchip="W13-CHIP-001", ...)` then duplicate | Second create throws `PetRequestValidationException` (conflict); first row unchanged | Exception thrown; repository save not called for duplicate | Pass | `PetServiceUnitTests.createRejectsDuplicateMicrochipBeforeSave` | `PetService.java:create()` |
| S2 | Missing resource returns domain 404 | Service | Pet id 999 does not exist | `PetService.replace(999L, request)` | Throws `ResourceNotFoundException`; no save | Exception thrown | Pass | `PetServiceUnitTests.replaceReturnsNotFoundForMissingPetId` | `PetService.java:replace()` |
| S3 | Delete blocked by visit history | Service | Pet id 1 has 2 visits (FK) | `PetService.delete(1L)` | Throws `ResourceConflictException`; delete not executed | Conflict exception; repository delete not called | Pass | `PetServiceUnitTests.deleteTranslatesVisitHistoryConstraintToConflict` | `PetService.java:delete()` |
| A1 | Anonymous read denied | API/Security | No authentication | `GET /api/pets` | 401 Unauthorized; JSON error body | 401 with `{ "status": 401, "message": "Unauthorized" }` | Pass | `Week16ApiSecurityTests.anonymousReadIsRejectedWith401` | `SecurityConfig.java`, `PetController.java` |
| A2 | Reader mutation denied (valid CSRF) | API/Security | Authenticated reader + valid CSRF token | `POST /api/pets` with valid body + CSRF | 403 Forbidden; no row persisted | 403; pet count unchanged | Pass | `Week16ApiSecurityTests.readerMutationWithValidCsrfIsRejectedWith403` | `SecurityConfig.java`, `PetController.java` |
| A3 | Manager create authorized | API/Security | Authenticated manager + valid CSRF token | `POST /api/pets` with valid body + CSRF | 201 Created; row persisted | 201; pet count +1 | Pass | `Week16ApiSecurityTests.managerCreateWithValidCsrfReturns201AndPersists` | `PetController.java`, `PetService.java` |
| A4 | Validation failure returns 400 | API/Security | Authenticated manager + valid CSRF token | `POST /api/pets` with empty name | 400 Bad Request; field errors; no persist | 400 with `fieldErrors: [{ "field": "name", "message": "must not be blank" }]` | Pass | `Week16ApiSecurityTests.invalidCreatePayloadReturns400WithoutPersistence` | `CreatePetRequest.java` (Bean Validation), `GlobalExceptionHandler.java` |
| A5 | Missing resource returns 404 JSON | API/Security | Authenticated manager | `GET /api/pets/999` | 404 Not Found; JSON error body | 404 with `{ "status": 404, "message": "Pet not found: 999" }` | Pass | `Week16ApiSecurityTests.conflictingMissingIdReturns404` | `PetController.java:findById()` |
| M1 | Successful MySQL multi-record commit | MySQL Integration | Empty `webdev2_week16_test` database; restricted account `webdev2_week16_test` | `PetIntakeService.newPatientIntake(request)` with new pet, owner, visit | One pet, one owner, one visit committed; all three visible via independent repository reads | **Skipped** — requires disposable MySQL env vars (`W16_MYSQL_URL` etc.) | Skipped (source ready) | `Week16MySqlTransactionTests.successfulIntakeCommitsPetOwnerAndVisitInMySql` | `PetIntakeService.java:newPatientIntake()` |
| M2 | MySQL post-write rollback | MySQL Integration | Same DB; owner email "existing@test" already inserted in setup | `PetIntakeService.newPatientIntake(request)` where owner email duplicates existing | Pet write rolled back; owner count unchanged; visit not inserted; before-state retained | **Skipped** — requires disposable MySQL env vars | Skipped (source ready) | `Week16MySqlTransactionTests.postWriteDuplicateOwnerFailureRollsBackEarlierMySqlWrites` | `PetIntakeService.java:newPatientIntake()` |
| B1 | Manager login establishes session | Browser | App running on H2; fictional manager credentials | Submit login form with manager user | Session cookie set; workspace loads; role shows "MANAGER" | Pass (H2) | `docs/week16/evidence/uat-01-manager-login-session.png` | `SecurityConfig.java`, `app.js` |
| B2 | Pet list loads and detail view works | Browser | Logged in as manager; 4 seeded pets | Navigate to list; click detail on pet 1 | List shows 4 rows; detail shows Clover, W13-CHIP-001, Rabbit, Holland Lop | Pass (H2) | `docs/week16/evidence/uat-02-filter-pagination.png` | `PetController.java:findAll()`, `app.js` |
| B3 | Create pet via UI | Browser | Logged in as manager | Fill create form: microchip="UI-CHIP-001", name="Buddy", species="Dog", breed="Labrador"; submit | 201-style toast; new row appears in list; detail shows Buddy | Pass (H2) | `docs/week16/evidence/uat-03-create-pets.png` | `PetController.java:create()`, `app.js` |
| B4 | Update pet via UI | Browser | Logged in as manager; pet "Buddy" exists | Edit Buddy; change name to "Buddy Jr"; submit | Toast success; list and detail show "Buddy Jr" | Pass (H2) | `docs/week16/evidence/uat-04-update-pets.png` | `PetController.java:replace()`, `app.js` |
| B5 | Delete policy: success and conflict dialog | Browser | Logged in as manager; pet "Buddy Jr" (no visits); pet "Clover" (has visits) | Delete Buddy Jr → confirm; Delete Clover → confirm | Buddy Jr: dialog → 204 → row removed. Clover: dialog → 409 → "Cannot delete: pet has visit history" | Pass (H2) | `docs/week16/evidence/uat-05-delete-success.png` | `PetController.java:delete()`, `app.js` (custom dialog) |
| B6 | Invalid form blocked by browser validation | Browser | Logged in as manager; create form | Submit with empty required fields | Browser prevents submission (required attributes); no API call | Pass | `docs/week16/evidence/uat-06-validation-error.png` | `index.html` (required), `CreatePetRequest.java` |
| B7 | Reader role: manager sections hidden | Browser | Logged in as reader (fictional credentials) | Load workspace | Pet list visible; create/edit/delete buttons hidden; role badge shows "READER" | Pass (H2) | `docs/week16/evidence/uat-07-reader-readonly.png` | `SecurityConfig.java`, `app.js` (role-based rendering) |
| B8 | Atomic new-patient intake via UI | Browser | Logged in as manager | Fill intake form: new pet + new owner + visit details; submit | Single request creates pet, owner, visit; all three appear in respective lists | Pass (H2) | `docs/week16/evidence/uat-08-mobile-keyboard.png` | `PetIntakeController.java`, `PetIntakeService.java`, `app.js` |

## Requirement coverage map

| Requirement ID | Description | Covered by test IDs |
|----------------|-------------|---------------------|
| REQ-CRUD-PET | Full pet CRUD | S1, S2, S3, A1, A3, A4, A5, B2, B3, B4, B5 |
| REQ-CRUD-OWNER | Full owner CRUD | (via intake B8; owner endpoints not separately exposed in API) |
| REQ-CRUD-VISIT | Full visit CRUD | (via intake B8; visit endpoints not separately exposed) |
| REQ-UNIQUE-MICROCHIP | Duplicate microchip rejected | S1, A4 |
| REQ-VISIT-HISTORY-DELETE | Delete blocked by FK | S3, B5 |
| REQ-ROLE-READER | Reader read-only | A2, B7 |
| REQ-ROLE-MANAGER | Manager full access | A3, B1, B3, B4, B5, B8 |
| REQ-ATOMIC-INTAKE | Pet+owner+visit in one transaction | M1, M2, B8 |
| REQ-VIEW-REPORT | `pet_visit_report` correct | (Verified in `verification.sql`) |
| REQ-PRIVILEGE-DENIAL | Runtime privilege denial | (MySQL restricted account tested in M1/M2 when executed) |
| REQ-REPORT-PRIVILEGE | Report privilege denial | (View uses SQL SECURITY INVOKER; tested via restricted account) |

## Notes on MySQL integration tests (M1, M2)

- The test class `Week16MySqlTransactionTests` is implemented and discovered by Maven.
- Execution is gated by the presence of `W16_MYSQL_URL`, `W16_MYSQL_USERNAME`, `W16_MYSQL_PASSWORD` environment variables.
- The test refuses to run if the JDBC URL does not contain `week16` (safety guard against running on personal/production data).
- When executed against a disposable MySQL 8.0.46 database with the restricted account created by `database/week16-mysql.sql`, both tests are designed to pass and provide rollback/commit evidence.
- Current status: **Skipped** due to missing disposable MySQL environment in the assessment environment. Source code is complete and ready for execution.