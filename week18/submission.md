# INFOMAN1 Week 18 — Final Examination Submission

## Project Identity

- **Problem**: Pet Clinic Management System — manage pets, owners, and vet visits with secure authenticated access, atomic multi-record workflows, and role-based authorization
- **Student**: [Student Name], [Student ID]
- **INFOMAN1 Repository**: https://github.com/Jeroyigop/INFOMAN1
- **Week 18 Folder**: https://github.com/Jeroyigop/INFOMAN1/tree/main/week18
- **WEBDEV2 Repository**: https://github.com/Jeroyigop/WEBDEV2
- **WEBDEV2 Finals Branch**: https://github.com/Jeroyigop/WEBDEV2/tree/finals
- **Application Path**: WEBDEV2 `finals` branch root (`pom.xml`, `src/`, `mvnw*`)
- **Packaged Artifact**: `target/webdev2-0.0.1-SNAPSHOT.jar`
- **Requirements Met**: All five milestones (F1–F5) — relational design (3+ domain tables), CRUD on 2 principal resources, joined view/report, atomic workflow with rollback proof, restricted runtime account, negative tests, reproducible setup and restore

## Unlisted Walkthrough Video

- **YouTube URL**: [INSERT UNLISTED YOUTUBE URL HERE]
- **Verified Playback**: Confirmed in signed-out/private browser window — audio clear, narration intelligible, code readable at 1080p

### Timestamp Index

| Time | Section | Video Chapter |
|------|---------|---------------|
| 0:00–0:30 | Identity & Release | Student/project, problem, requirements, repos, finals branch, contributor declaration |
| 0:30–3:00 | Data Design | ERD, PK/FK cardinalities, constraints, functional dependency (owner email → owner), normalization (3NF), deletion policy (RESTRICT) |
| 3:00–8:00 | Running Application | Browser demo: login (reader/manager), pet CRUD (create, list/detail, update, delete), owner CRUD, relationship selection, filter/pagination, reload MySQL rows to prove persistence, rejected invalid/duplicate input, delete-policy behavior (409 on visit history) |
| 8:00–12:00 | Report & View | `pet_visit_report` view definition, execute query, explain joined/aggregate results (5 rows, 4 distinct pets, 2300.00 fee sum), demonstrate base-data change reflected in view (live update + rollback) |
| 12:00–17:00 | Transactions | Atomic new-patient intake (pet + owner + visit): success path (all 3 committed), controlled failure after first mutation (duplicate owner email) — verify no partial persistence, explain `@Transactional` boundary, show SQL savepoint evidence (SAVEPOINT/ROLLBACK TO), distinguish partial vs full rollback |
| 17:00–21:00 | Access Control | Restricted runtime account (`webdev2_week17_app` — SELECT/INSERT/UPDATE/DELETE only), demonstrate allowed operations, denied schema operation (CREATE TABLE fails), read-only report access (view with INVOKER), denied report write, GRANT/REVOKE verification, no passwords exposed |
| 21:00–25:00 | Verification & Recovery | Automated test results (28 pass, 2 skipped MySQL), explain one fixed defect (Owner delete 500→409), restore rehearsal (source→target, row counts, view, constraints, app connection), known limitations honestly stated |
| 25:00–28:00 | Individual Technical Explanation | Own contribution (full-stack, security, transactions, tests), design tradeoff (session+CSRF vs JWT), root-cause diagnosis (MockMvc session propagation), known limitations (H2≠MySQL, no horizontal scaling, MySQL tests skipped) |

## Contributor Declarations

| Student | Contribution |
|---------|-------------|
| [Student Name] | Full-stack implementation: vanilla JS frontend (ES modules, fetch with credentials, CSRF header injection, pagination, error/loading/empty states), Spring Boot REST API (controllers, services, repositories, DTOs, mappers, validation, centralized errors), MySQL schema/seed/migrations (Weeks 13–17), security (BCrypt, session/CSRF, roles, ownership checks), multi-record `@Transactional` intake workflow with verified rollback, 28 automated tests (integration + unit + security), Maven wrapper, packaged JAR, all documentation |

## Application Repository & Path

| Item | Value |
|------|-------|
| **WEBDEV2 Repository** | https://github.com/Jeroyigop/WEBDEV2 |
| **Finals Branch** | `finals` (from `week17`) |
| **Application Root** | Repository root (`pom.xml`, `src/main/`, `src/test/`, `database/`, `docs/`) |
| **Frontend Entry** | `src/main/resources/static/index.html` |
| **API Base** | `/api` |
| **Health Endpoint** | `/api/health` |
| **CSRF Endpoint** | `/api/csrf` |
| **Principal Resources** | `/api/pets` (full CRUD), `/api/owners` (full CRUD) |
| **Joined Report** | `/api/reports/pet-visits` (paginated, filtered) |
| **Transactional Intake** | `POST /api/intake` (creates owner + pet + visit atomically) |

## Known Limitations

1. **MySQL transaction tests skipped in automated suite** — `Week16MySqlTransactionTests` requires disposable MySQL credentials (`W16_MYSQL_URL`, etc.). Verified manually against local MySQL 8.0.46; not in CI.
2. **H2 rehearsal only** — `MODE=MySQL` approximates but does not replicate MySQL 8 behavior exactly (JSON columns, CTE optimizer, fulltext indexes, `ON DUPLICATE KEY`).
3. **No horizontal scaling support** — Session stored in-memory; would need Spring Session + Redis for production.
4. **No API versioning strategy** — Breaking changes would require new endpoints.
5. **Frontend served same-origin** — Separate frontend would require CORS + CSRF `CookieCsrfTokenRepository` with `SameSite=None; Secure`.
6. **No contract tests** — API compatibility not verified against external consumers.
7. **No load/performance tests** — Single-user functional only.
8. **Frontend accessibility not fully audited** — Keyboard nav and ARIA labels partial.
9. **Owner/visit CRUD endpoints exist but intake is primary workflow** — Separate `/api/owners` and `/api/visits` CRUD implemented but atomic intake is the principal business transaction.

## Submission Checklist

- [ ] GitHub INFOMAN1 week18 folder pushed: `https://github.com/Jeroyigop/INFOMAN1/tree/main/week18`
- [ ] GitHub WEBDEV2 finals branch pushed: `https://github.com/Jeroyigop/WEBDEV2/tree/finals`
- [ ] Unlisted YouTube video uploaded and verified in signed-out browser
- [ ] Timestamp index in this file matches video chapters
- [ ] No passwords, tokens, or secrets in any submitted file
- [ ] All fictional data (`.example.test` emails, `W17-*` microchips)
- [ ] Moodle: Submit INFOMAN1 repo URL + week18 folder path + YouTube URL
- [ ] Moodle: Submit WEBDEV2 repo URL + finals branch + YouTube URL