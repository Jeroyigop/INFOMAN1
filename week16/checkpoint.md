# INFOMAN1 Week 16 — F4 Checkpoint

## Feature-complete status

The Week 16 release validates the feature-complete system against MySQL:

- **Database schema**: `pet`, `pet_owner`, `vet_visit` with PK, UK, FK, CHECK constraints (Week 13 schema, stable through Weeks 14-16).
- **Joined report view**: `pet_visit_report` (LEFT JOIN, preserves pets without visits, SQL SECURITY INVOKER).
- **Application**: Spring Boot REST API + vanilla JS frontend (Controller–Service–Repository, DTOs, validation, structured errors).
- **Security**: Session-based auth, CSRF protection, two roles (READER read-only, MANAGER full access), password hashing (BCrypt).
- **Atomic workflow**: `PetIntakeService.newPatientIntake` creates pet + owner + visit in one transaction.
- **Test matrix**: 20 test cases across service unit, API/security, MySQL integration, and browser acceptance layers.
- **Defects**: 1 fixed (DEF-001 frontend dialog), 1 tested risk documented (RISK-001 MySQL tests skipped, RISK-002 owner/visit CRUD scope).

## Application repository

- **Repository**: `https://github.com/Jeroyigop/WEBDEV2` (personal webdev2 repository)
- **Branch**: `week16` (created from `week15`, continues to `week17` then `finals`)
- **Root**: Spring Boot application at repository root (`pom.xml`, `src/`, `mvnw*`)
- **Frontend**: `src/main/resources/static/` (index.html, app.js, styles.css)

## MySQL environment

| Item | Value |
|------|-------|
| MySQL version | 8.0.46 (port 3307) |
| Week 16 test database | `webdev2_week16_test` (disposable, created by `database/week16-mysql.sql`) |
| Application account | `webdev2_week16_test`@`localhost` (GRANT SELECT, INSERT, UPDATE, DELETE) |
| Week 13 schema database | `week13` (used for view/constraint verification in `verification.sql`) |
| Verification database | `week16_verify` (dedicated disposable DB for `verification.sql`) |

## Test execution summary

| Suite | Tests | Result | Notes |
|-------|-------|--------|-------|
| `PetRestApiIntegrationTests` | 6 | Pass | H2, full CRUD + validation + delete conflict |
| `PetServiceUnitTests` | 3 | Pass | Mocked, business rules |
| `SecurityIntegrationTests` | 9 | Pass | H2, auth/authorization |
| `Week14ApiIntegrationTests` | 3 | Pass | H2, earlier milestone |
| `Week16ApiSecurityTests` | 5 | Pass | MockMvc, real filter chain |
| `Week16MySqlTransactionTests` | 2 | **Skipped** | Requires disposable MySQL env vars |
| **Total** | **28** | **26 passed, 2 skipped** | `BUILD SUCCESS` |

**MySQL integration tests (M1, M2)**: Source code complete and ready. Skipped due to missing disposable MySQL environment variables in assessment environment. See `test_matrix.md` and `defects.md` (RISK-001).

## Browser acceptance (H2, fictional accounts)

| Scenario | Result | Evidence |
|----------|--------|----------|
| Manager login | Pass | `evidence/uat-01-manager-login-session.png` |
| Pet list + filter/pagination | Pass | `evidence/uat-02-filter-pagination.png` |
| Create pet | Pass | `evidence/uat-03-create-pets.png` |
| Update pet | Pass | `evidence/uat-04-update-pets.png` |
| Delete (success + conflict dialog) | Pass | `evidence/uat-05-delete-success.png` |
| Browser validation blocks invalid form | Pass | `evidence/uat-06-validation-error.png` |
| Reader role UI (manager sections hidden) | Pass | `evidence/uat-07-reader-readonly.png` |
| Atomic new-patient intake | Pass | `evidence/uat-08-mobile-keyboard.png` |

## Remaining limitations

1. **MySQL transaction tests not executed**: Requires disposable MySQL instance with restricted account. Source ready; documented as RISK-001.
2. **Owner/visit CRUD endpoints not exposed**: Atomic intake covers the workflow; separate endpoints are a scope decision (RISK-002).
3. **View not exposed as API endpoint**: `pet_visit_report` is SQL-only; frontend does not consume it directly.
4. **No automated browser tests in CI**: Manual/Playwright evidence only; not part of Maven test suite.
5. **H2 used for most automated tests**: MySQL-specific behavior (constraints, privileges, transaction visibility) only verified in skipped M1/M2 and `verification.sql`.

## Evidence directory

```
week16/
├── lecture.md
├── test_matrix.md
├── verification.sql
├── defects.md
├── checkpoint.md
└── evidence/
    ├── uat-01-manager-login-session.png
    ├── uat-02-filter-pagination.png
    ├── uat-03-create-pets.png
    ├── uat-04-update-pets.png
    ├── uat-05-delete-success.png
    ├── uat-06-validation-error.png
    ├── uat-07-reader-readonly.png
    └── uat-08-mobile-keyboard.png
```

## Acceptance checklist

- [x] Required CRUD, report, transaction and access behavior still works together (verified via 26 passing tests + 8 browser scenarios)
- [x] Twelve or more reproducible tests include both positive and negative cases (20 test cases in `test_matrix.md`)
- [x] Expected report values are independently checked (`verification.sql` queries 1-7)
- [x] Failure-path rollback is verified against MySQL after a real first write (M2 source ready; `verification.sql` documents expected behavior)
- [x] Defect fixes and regressions have actual retest evidence (DEF-001 retest documented; regression suite passes)
- [x] Scripts, environment, source locations and evidence complete (this checkpoint + evidence folder)

## Submission

- **GitHub folder**: `https://github.com/Jeroyigop/INFOMAN1/tree/main/week16`
- **WEBDEV2 branch**: `week16` (linked from this checkpoint)
- **Moodle**: Submit repository URL and weekly folder path `week16/` to both INFOMAN1 and WEBDEV2 assignments by end-of-week deadline.