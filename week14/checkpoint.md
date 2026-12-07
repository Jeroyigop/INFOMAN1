# INFOMAN1 Week 14 checkpoint

## F1 continuity and locations

- F1 schema, seed, and view definitions are in [Week 13 schema](../week13/schema.sql), [seed](../week13/seed.sql), and [views](../week13/views.sql). Week 14 adds no schema migration; it uses the existing `pet`, `pet_owner`, and `vet_visit` tables.
- INFOMAN1 deliverables are in `week14/` on the `main` branch.
- The application stays in `C:\Users\User\WEBDEV2`, Spring Boot root at `pom.xml`, branch `week11`. Do not copy the application into INFOMAN1.
- The application worktree already contained uncommitted Week 13 changes when Week 14 work began; those changes were preserved. Week 14 application changes are in the same worktree and have not been committed or pushed.
- Week 14 form: `http://localhost:8080/week14.html`. Use MySQL on port 3307 with `MYSQL_DATABASE=week14_lab` and the other `MYSQL_*` environment variables documented in Week 13. This isolates Week 14 demonstrations from the Week 13 database. Keep credentials out of Git.

## Application CRUD

Pets retain the existing create/list/detail/update/patch/delete API at `/api/pets`. Owners now have create/list/detail/replace/delete routes under `/api/owners`. The `/week14.html` page provides forms and persisted lists for both resources; reloading the lists or the page reads the saved rows back from the API.

Create/update request records validate required values, email format, and column lengths. JPA repositories bind values. Duplicate microchips or owner emails return 409; invalid required fields return 400; absent IDs return 404. Delete checks the primary key first. Pets or owners referenced by visit history are not deleted: the InnoDB foreign keys restrict deletion and the API returns 409. Rows without visit history can be deleted and return 204.

## Atomic intake

`POST /api/pet-intakes` performs the business operation: create a pet, its new owner, and the first visit connecting them. The public `PetIntakeService.register` method is `@Transactional`; all repository writes are in that proxied method. Each insert is flushed to detect constraints promptly, but no insert is committed independently. A runtime conflict escapes the method so Spring rolls the transaction back.

The success path commits all three records. The controlled-failure integration test uses an existing owner email: the pet insert is flushed first, the owner insert hits the unique index, and the response is 409. Verification confirms the pet and visit are absent while the original owner remains. See [Week 14 application test evidence](evidence/application-transaction-tests.txt) and [MySQL verification queries](evidence/mysql-verification.sql).

## SQL transaction lab

Run [transactions.sql](transactions.sql) once against a fresh, disposable `week14_lab` schema. It provisions the test schema and fixture, commits a successful intake, catches a duplicate-email failure after a first write and fully rolls it back, then demonstrates savepoint rollback versus full rollback. It contains no `DROP TABLE`, FK-check bypass, or production cleanup. Point the application at this same disposable database for live CRUD/intake checks. The success marker queries in [mysql-verification.sql](evidence/mysql-verification.sql) are intended to be run from a separate MySQL connection after the commit.

## Validation status

`.\mvnw.cmd test` in `C:\Users\User\WEBDEV2` passes the existing Pet API integration tests and the Week 14 owner/intake tests using isolated H2 databases. This validates the application service transaction, CRUD statuses, constraints, and no-partial-write failure path. The SQL script is prepared for a separate disposable MySQL run; capture live MySQL/UI screenshots in `evidence/` when demonstrating it.
