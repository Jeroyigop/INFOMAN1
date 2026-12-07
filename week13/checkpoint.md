# Week 13 checkpoint

## Location and execution order

- INFOMAN1 deliverables: `week13/` in `Jeroyigop/INFOMAN1`, on the existing `main` branch.
- Application: `C:\Users\User\WEBDEV2`, Spring Boot root at `pom.xml`; current branch is `week11`. No new branch was created.
- Database: `week13`, a dedicated Week 13 schema on the existing WEBDEV2 MySQL server at port 3307. Do not run `schema.sql` against a database containing tables you need to preserve: it contains no DROP statements and will stop rather than replace existing tables. Use an empty disposable database for a retry; do not drop an unknown database.
- MySQL requirement: 8.0.16+; the Week 13 target server on port 3307 is MySQL 8.0.46.
- Execution order in a fresh database: `schema.sql` -> `seed.sql` -> `views.sql` -> `evidence/schema-inspection.sql` -> the evidence checks.
- JPA schema owner: manual SQL (`schema.sql`); Hibernate is configured to `validate`, never to create/drop the MySQL schema.

Example from a MySQL client, after confirming the target database is empty:

```sql
SOURCE C:/Users/User/INFOMAN1/week13/schema.sql;
SOURCE C:/Users/User/INFOMAN1/week13/seed.sql;
SOURCE C:/Users/User/INFOMAN1/week13/views.sql;
SOURCE C:/Users/User/INFOMAN1/week13/evidence/schema-inspection.sql;
```

`seed.sql` uses fixed IDs and is intended for one run in an empty schema. For retries, use a separate empty test database and set `MYSQL_DATABASE` to that database. Never rerun it on populated project data.

## Configuration

Set these local environment variables; do not put their values in Git:

| Variable | Local example/default |
|---|---|
| `MYSQL_HOST` | `localhost` |
| `MYSQL_PORT` | `3307` |
| `MYSQL_DATABASE` | `week13` |
| `MYSQL_USER` | `root` for the current local setup; use a restricted project account when available |
| `MYSQL_PASSWORD` | Set locally; never record or share the value |

The safe placeholder is `application.properties.example`. In the WEBDEV2 app, run the existing baseline tests with `.\mvnw.cmd test`. To start the API after loading the schema and setting the variables, run `.\mvnw.cmd spring-boot:run`; verify with `curl.exe "http://localhost:8080/api/pets?page=0&size=20"`.

## Requirement/evidence map

| Requirement | Evidence |
|---|---|
| REQ-01 paginated pet listing | `evidence/application-read.md`, `evidence/application-read-select.sql` |
| REQ-02 species filtering | `WEBDEV2/src/test/java/com/corales/webdev2/PetRestApiIntegrationTests.java` and `PetRepository.findBySpeciesIgnoreCase` |
| REQ-03 get by ID / 404 | `PetRestApiIntegrationTests.completeCrudWorkflowReturnsExpectedStatusesAndLocation` |
| REQ-04 create / unique microchip | `PetRestApiIntegrationTests.duplicateMicrochipReturnsConflictAndInvalidCreateReturnsBadRequest`, `evidence/reject-duplicate-microchip.sql` |
| REQ-05 replace and patch | `PetRestApiIntegrationTests.completeCrudWorkflowReturnsExpectedStatusesAndLocation` |
| REQ-06 delete with visit-history protection | `PetRestApiIntegrationTests.cannotDeletePetWithVisitHistory`, `evidence/reject-invalid-foreign-key.sql`, `evidence/api-delete-conflict.txt` |
| REQ-07 live joined view | `evidence/view-live-check.sql`, `evidence/view-output.txt` |
| DDL keys and constraints | `evidence/schema-inspection.sql`, `evidence/schema-inspection.txt` |

## Known issues and change log

- The current HTTP API manages pets only; owners and visits are represented in the database and view, but do not yet have CRUD endpoints.
- The view is a SQL read model, not an API endpoint or access-control boundary.
- A pet with visits is protected from deletion by the FK; the API translates that constraint into HTTP 409.
- Validation: WEBDEV2 tests passed (6 tests); the live API returned four seeded pets matching the SQL result. The view reflected a base-row change (fee 650.00 -> 651.00 -> 650.00 after rollback) and preserved a pet with no visits; duplicate and invalid-FK probes were rejected with MySQL errors 1062 and 1452. See `evidence/runtime-validation-report.md`.
- The new `week13` database was confirmed absent before creation, then built and seeded on the MySQL 8.0.46 server at port 3307. No existing database was altered, and the password was supplied only to local processes.
- Week 13 changes: added the reproducible three-table schema, deterministic fictional seed, joined view, evidence checks, JPA mappings for owner/visit constraints, explicit FK-delete conflict handling, and non-destructive schema validation.
- Existing MySQL databases and their data were not modified.
