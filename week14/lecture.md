# INFOMAN1 Week 14 — CRUD and Reliable Transactions

## Business invariant and transaction boundary

The F1 domain remains the pet clinic. A new-patient intake registers a pet, a new responsible owner, and the pet's first visit. The invariant for this operation is:

> An intake is complete only when the pet, owner, and linked first visit all exist; if any insert fails, none of the intake's rows remain.

The boundary is the public `PetIntakeService.register` method. `PetIntakeController` calls this Spring-managed service through its proxy. The service method is annotated `@Transactional`, and all three Spring Data repositories use the same transaction-bound persistence context and connection. It flushes each insert so a database constraint failure is detected before returning, but it does not commit early. A runtime exception leaves the method and causes Spring to roll back. The intake method does not catch and suppress a failure.

## CRUD and data integrity

The application supports persisted CRUD for the two principal resources:

- Pets: `GET /api/pets`, `GET /api/pets/{id}`, `POST /api/pets`, `PUT /api/pets/{id}`, `PATCH /api/pets/{id}`, and `DELETE /api/pets/{id}`.
- Owners: `GET /api/owners`, `GET /api/owners/{id}`, `POST /api/owners`, `PUT /api/owners/{id}`, and `DELETE /api/owners/{id}`.

The browser forms are at `/week14.html`. They call the JSON API, reload the resource lists after successful writes, and display validation or conflict errors. Persistence is performed by JPA repository binding, not SQL assembled from form values. API request records validate required and bounded fields; MySQL remains authoritative for unique and foreign-key constraints.

Before update or delete, each service finds the target by primary key. A missing row returns 404. Updates flush their row and return the persisted representation. Deletes return 204 only when a row was removed. Pets and owners with visit history are protected by InnoDB foreign keys; the service reports the conflict as HTTP 409 instead of silently removing history or disabling FK checks.

## ACID applied to intake

- **Atomicity:** pet, owner, and visit inserts commit together. The integration test forces an owner-email duplicate after the pet insert has flushed, then verifies that the pet was rolled back and the pre-existing owner remains.
- **Consistency:** nonblank and length checks, unique microchip/email constraints, required visit fields, nonnegative fee checks, and foreign keys must hold before commit. The service does not bypass database constraints.
- **Isolation:** MySQL/InnoDB protects the transaction's writes. If two requests try to register the same microchip or email, the unique index is the final arbiter; the losing intake returns a conflict and its earlier pet insert rolls back. The application does not rely on a pre-check as a concurrency lock.
- **Durability:** after a successful commit, the intake rows are read again through the list/detail API and can be verified from a separate MySQL connection. An ordinary application restart does not undo committed InnoDB rows.

## Full rollback and savepoint rollback

The controlled-failure scenario first inserts a pet inside a transaction, then deliberately violates the unique owner-email constraint. The failure handler rolls back the whole transaction. The post-check finds no pet with the failure marker, no visit for that intake, and exactly the original seeded owner.

The savepoint scenario is different. It updates the seeded pet, creates a savepoint, and then changes the owner's phone. `ROLLBACK TO SAVEPOINT` removes only the phone update; the earlier pet-name update remains visible inside the still-active transaction. A final full `ROLLBACK` removes that earlier update too. A savepoint is neither a commit nor a transaction boundary.

## Concurrency risk and control

A double submission can race: two intake requests may both pass an application-level “email available” or “microchip available” check before either inserts. The unique indexes on `pet.microchip_number` and `pet_owner.email` serialize the conflicting writes. The database rejects one request, and because the exception escapes the transactional service, the losing request's pet insert is rolled back as part of the same intake. The API translates the constraint failure to HTTP 409.

Deletion also has a deliberate concurrent-work policy. If a visit is committed first, the pet/owner FK prevents deletion. If deletion wins first, the later visit insert fails its FK. In neither order can a committed visit point to a missing pet or owner. The transaction test schema uses InnoDB, and the application never disables FK checks.

## Reproduction

Run `transactions.sql` only against its disposable `week14_lab` database and only once per fresh database. Its DDL and seed setup are outside the demonstrated transaction blocks. The script contains the success, caught duplicate-key failure, savepoint, and after-state queries. The application tests run with an isolated H2 database; use the live verification steps in `evidence/mysql-verification.sql` and the Week 14 checklist to capture MySQL-backed evidence.
