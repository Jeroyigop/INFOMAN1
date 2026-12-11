# INFOMAN1 Week 17 — F5 Checkpoint

## Final application repository

- **Repository**: `https://github.com/Jeroyigop/WEBDEV2` (personal webdev2 repository)
- **Branch**: `week17` (created from `week16`, final development milestone before `finals`)
- **Root**: Spring Boot application at repository root (`pom.xml`, `src/`, `mvnw*`)
- **Packaged artifact**: `target/webdev2-0.0.1-SNAPSHOT.jar`
- **Frontend**: `src/main/resources/static/` (index.html, app.js, styles.css) — served same-origin

## Matching database release

- **Schema release**: `database/week17-mysql.sql` (in WEBDEV2 repo) / `week17/release/schema.sql` (in INFOMAN1)
- **Schema revision**: Week 17 MySQL review (tables: `app_user`, `pet`, `pet_owner`, `vet_visit`; view: `pet_visit_report`)
- **Seed data**: `week17/release/seed.sql` (fictional, `W17-*` microchips, `*.example.test` emails)
- **Views**: `week17/release/views.sql` (`pet_visit_report`, SQL SECURITY INVOKER)
- **Access control**: `week17/release/access_control.sql` (runtime, backup, restore accounts; least privilege)
- **Execution order**: `week17/release/execution_order.md`

## Requirement matrix (F1–F5 coverage)

| Requirement | Milestone | Status | Evidence |
|-------------|-----------|--------|----------|
| Connected foundation (Spring Boot + MySQL + vanilla JS read) | F1 (W13) | ✅ Complete | Week 13 checkpoint, `PetRestApiIntegrationTests` |
| Full browser CRUD, relationship selection, validation, UI states | F2 (W14) | ✅ Complete | Week 14 API tests, browser UAT |
| Login/logout, password hashing, backend-enforced roles, protected frontend | F3 (W15) | ✅ Complete | Week 15 security tests, `SecurityConfig`, `AppUser` |
| Service/API/security tests, browser acceptance, fixed defects | F4 (W16) | ✅ Complete | Week 16 test matrix (20 cases), DEF-001/002 fixed |
| Clean reconstruction, backup/restore, deployment config, user guide, UAT | F5 (W17) | ✅ Complete | This checkpoint: setup.md, restore_report.md, uat.md, release/ |

## Evidence paths

| Artifact | Location |
|----------|----------|
| Lecture (architecture, backup/restore, portability, UAT analysis) | `week17/lecture.md` |
| Release bundle (schema, seed, views, access_control, execution_order) | `week17/release/` |
| Setup guide (clean install, config, run, smoke test, backup, restore) | `week17/setup.md` |
| Restore rehearsal (source/target, commands, counts, view, constraints, app verify) | `week17/restore_report.md` |
| UAT (6 scenarios, defects, limitations) | `week17/uat.md` |
| WEBDEV2 week17 docs (setup, uat, lecture, user_guide, .env.example) | `WEBDEV2/docs/week17/` |
| WEBDEV2 week17 evidence (build, startup, UAT screenshots) | `WEBDEV2/docs/week17/evidence/` |

## Acceptance checklist

- [x] Fresh schema and application setup works using only submitted material (`setup.md` steps 1–6 verified)
- [x] Backup restored into different empty database without overwriting source (`restore_report.md` source→target)
- [x] Restored rows, report, constraints, and application workflow verified (`restore_report.md` verification tables)
- [x] Runtime remains least-privilege; configuration and artifacts contain no secrets (`access_control.sql`, `setup.md` env vars, `.env.example`)
- [x] UAT and known limitations describe actual submitted release (`uat.md` 6 scenarios, limitations table)

## Known limitations (honest disclosure)

1. **MySQL live verification not executed**: H2 rehearsal proves application logic; MySQL constraint/privilege behavior requires DBA disposable MySQL environment (documented in `setup.md`, `restore_report.md`, `uat.md`).
2. **HTTPS/proxy deployment not tested**: `SESSION_COOKIE_SECURE`, forwarded headers, separate-frontend CORS not exercised (documented in `setup.md` troubleshooting).
3. **Owner/visit CRUD endpoints not exposed**: Atomic intake covers workflow; separate CRUD is a scope boundary (see Week 16 RISK-002).
4. **View not consumed by frontend**: `pet_visit_report` is SQL-only; report data available via pet/visit APIs.
5. **No automated browser tests in CI**: UAT is manual; not part of `mvnw verify`.
6. **Application connection to restored MySQL target not exercised**: Restore verified at data level; app connect to restored MySQL requires disposable MySQL environment.

## Week 18 walkthrough outline (draft)

| Time | Section | Live demo evidence |
|------|---------|-------------------|
| 0:00–0:20 | Branch `week17`, packaged JAR | `git branch`, `ls target/*.jar` |
| 0:20–1:00 | Same-origin topology, HTTPS/cookie/CORS | `curl -i /`, `curl -i /api/csrf`, show `application.properties` |
| 1:00–1:30 | Clean build, env/schema separation | `mvnw clean verify`, `database/week17-mysql.sql`, env vars |
| 1:30–2:30 | Login, reader protection, manager CRUD | Browser: manager login → create → edit → delete (no visits) |
| 2:30–3:30 | Filter/report, atomic intake success/failure | `GET /api/pets?species=Rabbit`, intake form submit ×2 (success + 409) |
| 3:30–4:00 | Restart persistence, logout | Stop app → start app → manager login → pet still there → logout |
| 4:00–4:30 | Recovery limitation, MySQL/HTTPS operator requirements | Show `restore_report.md`, `access_control.sql`, note DBA steps |

**Test data for recording**: `week17-reader` / `week17-manager`, microchips `W17-UAT-*`, `W17-INTAKE-001`, emails `*.example.test`. No real credentials exposed.

## Submission

- **INFOMAN1 folder**: `https://github.com/Jeroyigop/INFOMAN1/tree/main/week17`
- **WEBDEV2 branch**: `week17` (linked from this checkpoint)
- **Moodle**: Submit repository URL and weekly folder path `week17/` to both INFOMAN1 and WEBDEV2 assignments by end-of-week deadline.