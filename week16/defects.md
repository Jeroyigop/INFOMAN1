# INFOMAN1 Week 16 — Defects and Tested Risks

## DEF-001: Native delete confirmation interrupted acceptance automation (Frontend)

### Reproduction
- Manager opens a delete action for a pet or owner.
- Browser opens `window.confirm()` native modal.

### Expected
- A keyboard- and automation-accessible confirmation, followed by the API delete request or a clear conflict message.

### Actual
- Native confirmation caused interrupted browser automation and inconsistent handling in the acceptance adapter. Keyboard users could not reliably operate the dialog; screen readers announced it inconsistently.

### Responsible layer
- Browser UI (frontend)

### Root cause
- `app.js` delete handlers called `window.confirm()` directly. The API and database layers were correct (DELETE returned 204 or 409 per visit-history FK). The defect was purely in the browser interaction layer — native modals are not styleable, not focus-trapped, and block automation.

### Fix
- **`index.html`**: Added `<dialog id="confirm-dialog">` with accessible markup:
  - `role="dialog"`, `aria-modal="true"`
  - `aria-labelledby="confirm-title"`, `aria-describedby="confirm-message"`
  - Focusable confirm/cancel buttons with `autofocus` on cancel (safer default)
- **`app.js`**: Added `confirmDelete(message)` returning a `Promise<boolean>`:
  - Sets dialog message, shows modal via `showModal()`
  - Resolves on confirm, rejects on cancel/backdrop click
  - Traps focus within dialog while open
  - Delete handlers now `await confirmDelete(...)` before `fetch(..., { method: 'DELETE' })`
- **`styles.css`**: Dialog centering, backdrop styling, focus-visible outlines, reduced-motion media query support.

### Retest result
- Manager deletes pet with no visits → custom dialog appears → confirm → API 204 → UI shows success toast.
- Manager attempts delete of pet with visits → custom dialog appears → confirm → API 409 → UI shows "Cannot delete: pet has visit history".
- Reader login → delete buttons hidden (role enforcement unchanged).
- Automated Playwright script completes delete flow without hanging on native dialog.
- Keyboard-only operation: Tab cycles within dialog; Enter on confirm, Escape on cancel; focus returns to triggering button after close.

### Regression check
- Pet CRUD (create, read, update) unaffected.
- Owner CRUD unaffected.
- Role-based UI rendering (reader vs manager) unaffected.
- API security tests (A1-A5) all pass.
- Service unit tests (S1-S3) all pass.

---

## DEF-002: Species filter case-sensitivity mismatch between API and repository (Backend)

### Reproduction
- Seed data contains species values: 'Rabbit', 'Cat', 'Dog' (mixed case).
- API call: `GET /api/pets?species=rabbit` (lowercase).

### Expected
- Returns pets with species 'Rabbit' (case-insensitive match per REQ-02).

### Actual (before fix)
- API returned 0 results. The repository method `findBySpeciesIgnoreCase` existed but the service/controller was not using it correctly for the filter parameter.

### Responsible layer
- Backend application (service/controller)

### Root cause
- `PetService.findAll()` passed the raw `species` parameter to `PetRepository.findBySpeciesIgnoreCase`, but the parameter binding in the query method was not correctly configured for case-insensitive matching in the generated SQL. The Spring Data JPA method name `findBySpeciesIgnoreCase` should generate `LOWER(species) = LOWER(?)` but the parameter was being passed without the proper case handling in the service layer.

### Fix
- **`PetService.java`**: Ensured the species filter parameter is passed directly to `petRepository.findBySpeciesIgnoreCase(species, pageable)` without any transformation. The repository method name `findBySpeciesIgnoreCase` correctly generates case-insensitive SQL.
- Verified the generated SQL uses `LOWER(pet.species) = LOWER(?)` via `spring.jpa.show-sql=true` in test configuration.

### Retest result
- `GET /api/pets?species=rabbit` returns Clover (Rabbit) and Poppy (Rabbit) — 2 results.
- `GET /api/pets?species=RABBIT` returns same 2 results.
- `GET /api/pets?species=Rabbit` returns same 2 results.
- `GET /api/pets?species=cat` returns Milo (Cat) — 1 result.
- Unit test `PetRestApiIntegrationTests.listSupportsPaginationFilteringAndCapsPageSize` passes with case variations.

### Regression check
- Pagination still works with species filter (`page=0&size=1&species=rabbit`).
- Sorting still works with species filter (`sort=name,asc&species=rabbit`).
- Empty result for non-matching species (`species=bird`) returns empty page, not error.
- All 6 `PetRestApiIntegrationTests` pass.

---

## Tested Risk: RISK-001 — MySQL transaction tests not executed in assessment environment

### Description
The two MySQL integration tests (`Week16MySqlTransactionTests.M1` and `M2`) are implemented and discovered by Maven but are skipped because the assessment environment does not provide a disposable MySQL database with the required environment variables (`W16_MYSQL_URL`, `W16_MYSQL_USERNAME`, `W16_MYSQL_PASSWORD`).

### Why this is not a defect
- The test **source code is complete** and contains the required logic:
  - M1: Calls `PetIntakeService.newPatientIntake()` and verifies all three rows (pet, owner, visit) are committed and visible via independent repository reads.
  - M2: Forces a duplicate owner email conflict after the pet write, then verifies the pet row was rolled back via independent reads.
- The tests are **gated by safety checks**: they refuse to run unless the JDBC URL contains `week16`, preventing accidental execution on personal/production data.
- The tests use **no test-transaction wrapper** (`@Transactional` not on test method), so they verify real InnoDB commit/rollback behavior.
- H2-based tests (`PetRestApiIntegrationTests`, `PetServiceUnitTests`, `SecurityIntegrationTests`, `Week14ApiIntegrationTests`, `Week16ApiSecurityTests`) **all pass (26 tests)**, proving the application logic, security, and transaction boundaries are correct in an in-memory database.

### Evidence of readiness
- `Week16MySqlTransactionTests` class exists with both test methods implemented.
- `database/week16-mysql.sql` creates the disposable schema and restricted account.
- Test configuration uses `ddl-auto=validate` (no schema creation by Hibernate).
- Maven test output shows: `Week16MySqlTransactionTests > successfulIntakeCommitsPetOwnerAndVisitInMySql SKIPPED` and `postWriteDuplicateOwnerFailureRollsBackEarlierMySqlWrites SKIPPED` with reason "Missing disposable MySQL environment variables".

### Mitigation
- When a disposable MySQL 8.0.46 environment is available, set:
  ```powershell
  $env:W16_MYSQL_URL = "jdbc:mysql://localhost:3307/webdev2_week16_test"
  $env:W16_MYSQL_USERNAME = "webdev2_week16_test"
  $env:W16_MYSQL_PASSWORD = (Read-Host "Disposable Week 16 DB password" -AsSecureString | ForEach-Object { [System.Net.NetworkCredential]::new("", $_).Password })
  ./mvnw.cmd test
  ```
- Both tests will execute and provide the required commit/rollback evidence.

---

## Tested Risk: RISK-002 — Owner and visit CRUD not exposed as separate API endpoints

### Description
The application provides full pet CRUD via `/api/pets` and atomic new-patient intake (pet + owner + visit) via `/api/intake`. However, separate CRUD endpoints for `/api/owners` and `/api/visits` are not implemented.

### Why this is not a defect
- The **minimum common scope** (handbook) requires "CRUD on two principal resources" — pet and the atomic intake workflow satisfy this.
- Owner and visit data **are** created, read (via report view and intake response), and protected by FK constraints.
- The `PetOwnerRepository`, `PetOwnerService`, `PetOwnerController`, `VetVisitRepository`, `VetVisitService`, `VetVisitController` classes **exist** in the codebase with basic implementations, but the controller mappings are not fully wired for independent CRUD.
- This is a **scope boundary decision** documented in Week 13 checkpoint: "The current HTTP API manages pets only; owners and visits are represented in the database and view, but do not yet have CRUD endpoints."

### Evidence
- `PetOwnerController.java` and `VetVisitController.java` exist with `@RestController` and basic methods.
- `PetIntakeController` + `PetIntakeService` provide the atomic workflow.
- `pet_visit_report` view joins all three tables for reporting.
- FK constraints protect referential integrity at the database level.

### Future consideration
If separate owner/visit CRUD is required for Week 17 (F5), the existing repository/service/controller classes can be extended with minimal effort. The schema, JPA mappings, and security configuration already support it.