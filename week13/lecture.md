# INFOMAN1 Week 13 — Connected Database Foundation and Views

## Project and scope

This checkpoint continues the WEBDEV2 Spring Boot Pet REST API. It does not use the unrelated EventHub midterm database. The application currently exposes pet CRUD and list operations; this checkpoint adds a normalized owner/visit schema and a joined report view without adding a second application copy.

## Six checkable requirements and baseline audit

| ID | Requirement | Baseline status | Source/evidence |
|---|---|---|---|
| REQ-01 | A caller can list pets in pages, with a bounded page size and supported sort fields. | Working in the API and H2 integration test; MySQL read is verified separately in Week 13 evidence. | `WEBDEV2/src/main/java/com/corales/webdev2/PetController.java` (`findAll`); `PetService.java` (`findAll`); `PetRestApiIntegrationTests.java` (`listSupportsPaginationFilteringAndCapsPageSize`) |
| REQ-02 | A caller can filter the paginated pet list by species without case sensitivity. | Working in the API and H2 integration test. | `PetRepository.java` (`findBySpeciesIgnoreCase`); `PetRestApiIntegrationTests.java` (`listSupportsPaginationFilteringAndCapsPageSize`) |
| REQ-03 | A caller can retrieve one pet by ID; a missing ID returns 404. | Working in the API and H2 integration test. | `PetController.java` (`findById`); `PetService.java` (`findById`); `PetRestApiIntegrationTests.java` (`completeCrudWorkflowReturnsExpectedStatusesAndLocation`) |
| REQ-04 | A caller can register a pet with required bounded fields and a unique microchip number. | Working in the API and H2 integration test. | `CreatePetRequest.java`; `Pet.java`; `PetRestApiIntegrationTests.java` (`duplicateMicrochipReturnsConflictAndInvalidCreateReturnsBadRequest`) |
| REQ-05 | A caller can replace or partially update a pet; invalid values and duplicate microchips are rejected. | Working in the API and H2 integration test. | `PetController.java` (`replace`, `patch`); `PetService.java`; `PetRestApiIntegrationTests.java` (`completeCrudWorkflowReturnsExpectedStatusesAndLocation`, `duplicateMicrochipReturnsConflictAndInvalidCreateReturnsBadRequest`) |
| REQ-06 | A caller can delete a pet with no visit history; a pet with visit history is preserved and the API returns a conflict. | The no-history delete was working. The FK-protected conflict path is added and tested in this checkpoint. | `PetController.java` (`delete`); `PetService.java`; `PetRestApiIntegrationTests.java` (`cannotDeletePetWithVisitHistory`) |
| REQ-07 | Staff can query a pet visit report showing pet, responsible owner, and visit facts, including pets without visits. | Added in this checkpoint as a SQL view; it is not exposed as an HTTP endpoint. | `views.sql`; `evidence/view-live-check.sql`; `evidence/view-output.txt` |

### Baseline inventory

| Area | Status before Week 13 | Evidence |
|---|---|---|
| Pet entity, unique microchip, required fields | Working; the JPA entity maps `pet`. | `WEBDEV2/src/main/java/com/corales/webdev2/Pet.java` |
| Pet list, filter, pagination, sorting | Working; API behavior is covered by the existing integration suite. | `PetController.java`, `PetService.java`, `PetRepository.java`, `PetRestApiIntegrationTests.java` |
| Create, get, replace, patch, delete | Working for the single-table baseline. | `PetController.java`, `PetService.java`, `PetRestApiIntegrationTests.java` |
| MySQL datasource | Configured for localhost port 3307 and an environment-supplied password; Week 13 defaults to its dedicated `week13` database. | `WEBDEV2/src/main/resources/application.properties` |
| Schema ownership | Unsafe for manual SQL before this checkpoint: `ddl-auto=create-drop` could recreate/drop mapped tables. | Changed to `validate`; schema DDL is now owned by `week13/schema.sql`. |
| Owners, visit history, joined report | Missing before this checkpoint. | Added as `pet_owner`, `vet_visit`, and `pet_visit_report`. |

## Relational design

The visit is an event that records which owner was responsible for a pet at that visit. The schema does not claim that a person is the pet's permanent owner; this also accommodates transfers without duplicating owner details in every visit.

```mermaid
erDiagram
    PET ||--o{ VET_VISIT : receives
    PET_OWNER ||--o{ VET_VISIT : responsible_for

    PET {
        BIGINT id PK
        VARCHAR microchip_number UK "NOT NULL"
        VARCHAR name "NOT NULL"
        VARCHAR species "NOT NULL"
        VARCHAR breed "NOT NULL"
    }
    PET_OWNER {
        BIGINT id PK
        VARCHAR full_name "NOT NULL"
        VARCHAR email UK "NOT NULL"
        VARCHAR phone "NULL"
    }
    VET_VISIT {
        BIGINT id PK
        BIGINT pet_id FK "NOT NULL"
        BIGINT owner_id FK "NOT NULL"
        DATETIME visit_at "NOT NULL"
        VARCHAR visit_type "NOT NULL"
        VARCHAR notes "NULL"
        DECIMAL fee "NOT NULL DEFAULT 0.00"
    }
```

Each visit references exactly one pet and one responsible owner. A pet or owner can have zero or many visits. `notes` and an owner's `phone` are optional; the visit's two foreign keys and all report-defining facts are required. The FK delete rule is RESTRICT by default so a pet with medical/visit history cannot be deleted accidentally.

### Functional dependencies and anomaly prevented

- `pet.id -> microchip_number, name, species, breed`; `microchip_number` is also unique.
- `pet_owner.id -> full_name, email, phone`; `email` is unique.
- `vet_visit.id -> pet_id, owner_id, visit_at, visit_type, notes, fee`.

If an owner's name, email, and phone were copied into every visit row, correcting one phone number would require updating many visits and could leave inconsistent values. Keeping those facts once in `pet_owner` avoids that update anomaly. Deleting a visit does not delete the owner or pet. Foreign keys ensure each visit points to existing rows.

## View versus table

`pet_visit_report` is a normal view: MySQL stores its SELECT definition, not a second copy of the rows. It joins the three base tables and uses `LEFT JOIN` so a pet with no visit still appears with NULL visit/owner columns. Each row represents a visit, or one NULL-extended row for a pet without visits. Updating a base visit changes the next view query without recreating the view. The view is intended for reads; writes use `pet`, `pet_owner`, or `vet_visit` directly. This view has no aggregate or `GROUP BY`.

The view is not automatically a security boundary. This definition uses `SQL SECURITY INVOKER`; callers still need the required underlying-table privileges, and grants must be reviewed before using it for access control.

## Application read path

The application is a JSON REST API (there is no rendered HTML screen in the current WEBDEV2 source). A caller sends `GET /api/pets?page=0&size=20` to `PetController.findAll`. `PetService.findAll` applies paging, sort, and optional species filtering. `PetRepository` uses Spring Data JPA; Hibernate issues SQL through JDBC and `com.mysql.cj.jdbc.Driver` to read `pet`. The controller returns a page of `PetResponse` JSON. `evidence/application-read.md` records the SQL result and matching API response.

JPA now uses `ddl-auto=validate`: it checks the mapped schema at startup but does not create/drop tables or views. `schema.sql` owns DDL; seed and view definitions are run explicitly. The existing H2-based integration tests override this setting with `create-drop` only for their isolated in-memory test database.

## Configuration and secret handling

The application reads `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_DATABASE`, `MYSQL_USER`, and `MYSQL_PASSWORD` from its environment. `application.properties.example` contains placeholders only. Do not commit `.env`, a local properties file with credentials, passwords in SQL, or a full JDBC URL containing secrets. A browser must never receive the database password; only the backend connects to MySQL. The current local fallback username remains `root` for compatibility; prefer a restricted project account when one is available.
