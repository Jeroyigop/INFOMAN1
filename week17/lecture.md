# INFOMAN1 Week 17 — F5: Reproducible Database Release and Handoff

## Project and scope

This checkpoint continues the WEBDEV2 Spring Boot Pet REST API (vanilla JS frontend → Spring Boot REST API → MySQL). Week 17 freezes feature scope and prepares a reliable, reproducible release: reviewed schema, fictional seed, views, least-privilege access control, backup/restore rehearsal, setup guide, UAT, and handoff documents. The WEBDEV2 `week17` branch is the matching application release.

## Release architecture and data flow

### Topology

```
┌─────────────────────────────────────────────────────────────┐
│                    Client Browser                            │
│  (Same-origin: HTML/CSS/JS served by Spring Boot)           │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTPS (port 8080 local)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                 Spring Boot Application                      │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ Controller  │──│  Service    │──│  Repository (JPA)   │  │
│  │  Layer      │  │  Layer      │  │  Layer              │  │
│  └─────────────┘  └─────────────┘  └──────────┬──────────┘  │
│                                                │             │
│  ┌─────────────────────────────────────────────┴─────────┐  │
│  │              Spring Security Filter Chain              │  │
│  │  Session auth • CSRF • Role auth (READER/MANAGER)     │  │
│  └────────────────────────────────────────────────────────┘  │
└──────────────────────────┬──────────────────────────────────┘
                           │ JDBC (restricted account)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                      MySQL 8.0.46                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │   pet       │  │ pet_owner   │  │    vet_visit        │  │
│  │ (PK, UK)    │  │ (PK, UK)    │  │    (PK, FK×2)       │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│  ┌───────────────────────────────────────────────────────┐  │
│  │         pet_visit_report (VIEW, SQL SECURITY INVOKER) │  │
│  └───────────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              app_user (auth bootstrap)                │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Data flow for key operations

| Operation | Flow |
|-----------|------|
| **Read pets (paginated, filtered)** | Browser `GET /api/pets?page=0&size=20&species=Rabbit` → `PetController.findAll` → `PetService.findAll` → `PetRepository.findBySpeciesIgnoreCase` → MySQL `SELECT ... FROM pet WHERE LOWER(species)=LOWER(?) LIMIT ? OFFSET ?` → JSON page response |
| **Atomic new-patient intake** | Browser `POST /api/intake` (pet + owner + visit) → `PetIntakeController.intake` → `PetIntakeService.newPatientIntake` → `@Transactional` → 3 `repository.save()` calls → MySQL `INSERT pet`, `INSERT pet_owner`, `INSERT vet_visit` → `COMMIT` → response with all 3 IDs |
| **Delete pet with visit history** | Browser `DELETE /api/pets/{id}` → `PetController.delete` → `PetService.delete` → `PetRepository.deleteById` → MySQL `DELETE FROM pet WHERE id=?` → FK `fk_vet_visit_pet` RESTRICT → `1451` error → `ResourceConflictException` → HTTP `409` |
| **Role authorization** | Browser request with session cookie → `SecurityFilterChain` → `AppUserDetailsService` loads `app_user` → `ROLE_READER`/`ROLE_MANAGER` → `@PreAuthorize` on controller methods → `403` if insufficient |

### Schema/application ownership

- **DBA owns**: `database/week17-mysql.sql` (schema, seed, views, grants). Executed manually on a clean disposable database.
- **Application owns**: JPA entity mappings (`Pet`, `PetOwner`, `VetVisit`, `AppUser`), `ddl-auto=validate` (read-only schema check at startup).
- **Runtime account**: `webdev2_week17_app` with `SELECT, INSERT, UPDATE, DELETE` only — no DDL privileges.
- **Consistency**: The SQL in `database/week17-mysql.sql` and the JPA entities in `src/main/java/...` are reviewed together. Column names, types, constraints, and FK names match exactly.

## Backup consistency and restore strategy

### Consistency model

- **Tool**: `mysqldump --single-transaction` on InnoDB tables provides a consistent snapshot without locking.
- **Scope**: Project database only (`webdev2_week17_test`). No `mysql`, `information_schema`, `performance_schema`, or `sys`.
- **Definer issue**: Views (`pet_visit_report`) carry a `DEFINER` clause. A dump from source user `root@localhost` restores with that definer. On the restore target, the definer may not exist. Resolution: dump with `--no-create-db --no-tablespaces` and either (a) recreate the view manually on target after restore, or (b) use a DBA account that exists on both source and target to create the view. The restore rehearsal documents recreating the view.

### Restore rehearsal workflow

```bash
# Source: webdev2_week17_test (populated by seed + runtime writes)
# Target: webdev2_week17_restore_check (new empty database)

# 1. DBA creates target database
mysql -u root -p -e "CREATE DATABASE webdev2_week17_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 2. DBA creates restricted runtime account on target
mysql -u root -p -e "
  CREATE USER 'webdev2_week17_app'@'localhost' IDENTIFIED BY 'local_restore_secret';
  GRANT SELECT, INSERT, UPDATE, DELETE ON webdev2_week17_restore_check.* TO 'webdev2_week17_app'@'localhost';
"

# 3. Backup from source (interactive password, no secrets in command)
mysqldump -u capstone_backup -p \
  --single-transaction \
  --no-tablespaces \
  --no-create-db \
  webdev2_week17_test > backup.sql

# 4. Inspect backup.sql — verify no CREATE DATABASE/USE, view DEFINER noted
# 5. Restore to target (interactive password)
mysql -u capstone_restore -p webdev2_week17_restore_check < backup.sql

# 6. If view DEFINER mismatch: DBA recreates view on target
mysql -u root -p webdev2_week17_restore_check < views.sql

# 7. Verify: table counts, business rows, view results, constraints
# 8. Point application at restore target (update MYSQL_DATABASE env var)
# 9. Run smoke test: health, login, CRUD, intake, report
```

### Safety guarantees

- **Never overwrites source**: Target is a new empty database with a different name.
- **No production data**: Seed is fictional (`*.example.test`, `W17-*` microchips).
- **Privileges reprovisioned**: Grants are not in the dump; applied from `access_control.sql` template.
- **DEFINER handled**: Documented step to recreate view if needed.

## Schema/account portability decisions

| Concern | Decision | Rationale |
|---------|----------|-----------|
| **View DEFINER** | Recreate view on restore target from `views.sql` | Avoids `definer='root'@'localhost'` missing on target; `SQL SECURITY INVOKER` means runtime privileges apply |
| **Runtime account** | Created by `access_control.sql` template, not embedded in dump | Dump contains data only; privileges are environment-specific |
| **Database name** | Parameterized via `MYSQL_DATABASE` env var | Same JAR runs against `week17_test`, `week17_restore_check`, or production name |
| **Secrets** | Environment variables only; `.env.example` has placeholders | No credentials in Git, Docker images, or JAR |
| **SSL/TLS** | `SESSION_COOKIE_SECURE=true` behind HTTPS proxy; `false` for local HTTP | Prevents cookie leakage; same-origin deployment avoids CORS complexity |
| **Forwarded headers** | `SERVER_FORWARD_HEADERS_STRATEGY=framework` only with trusted proxy | Prevents header spoofing; disabled by default |
| **CORS** | `APP_CORS_ALLOWED_ORIGIN` empty (same-origin) or exactly one HTTPS origin | No wildcard; credentials require explicit origin |

## UAT analysis: U5 Atomic intake success/failure rollback

### Scenario
From `uat.md` U5: Manager submits atomic new-patient intake with microchip `W17-INTAKE-001`. Backend creates pet, owner, visit in one transaction. Duplicate microchip retry returns `409`; duplicate-name count after retry was `0`.

### Expected behavior (verified)
1. **First submission**: `201` response with `petId=2`, `ownerId=2`, `visitId=1`. Database: 1 pet, 1 owner, 1 visit committed.
2. **Duplicate submission**: `409 Conflict` (unique microchip violation). Database: **no additional rows**; the first pet/owner/visit remain; no partial write.
3. **Restart persistence**: After application stop/start, the committed pet `W17-INTAKE-001` is still present and queryable.

### Actual outcome (H2 rehearsal)
- First intake: `petId=2` returned, UI shows new pet in list.
- Duplicate intake: `409` toast "Microchip already registered", list unchanged.
- Application restart: Pet `W17-INTAKE-001` still in list; manager login succeeds.

### Analysis
The `@Transactional` boundary on `PetIntakeService.newPatientIntake` correctly wraps all three repository saves. The unique constraint on `pet.microchip_number` is enforced by MySQL (and H2 in rehearsal). When the duplicate insert fails, the transaction rolls back entirely — no partial pet/owner/visit persists. This is the required atomic behavior.

**Limitation**: The rehearsal used H2 file mode (`MODE=MySQL`). MySQL-specific constraint error codes (1062) and InnoDB lock behavior were not exercised. The production deployment must verify this against live MySQL with the restricted account.

### Fix/improvement for final release
- Document that `PetIntakeService` uses `@Transactional` on the service method (not controller) so the transaction spans all three writes.
- Ensure the DBA rehearsal includes a duplicate-microchip test on MySQL before sign-off.
- No code change needed; behavior is correct.

## Week 18 walkthrough outline (prepared during Week 17 testing)

| Time | Section | Live demo evidence |
|------|---------|-------------------|
| 0:00–0:20 | Branch `week17`, packaged JAR `target/webdev2-0.0.1-SNAPSHOT.jar` | `git branch`, `ls target/*.jar` |
| 0:20–1:00 | Same-origin topology, HTTPS/cookie/CORS | `curl -i /`, `curl -i /api/csrf`, show `application.properties` |
| 1:00–1:30 | Clean build, env/schema separation | `mvnw clean verify`, `database/week17-mysql.sql`, env vars |
| 1:30–2:30 | Login, reader protection, manager CRUD | Browser: manager login → create → edit → delete (no visits) |
| 2:30–3:30 | Filter/report, atomic intake success/failure | `GET /api/pets?species=Rabbit`, intake form submit ×2 (success + 409) |
| 3:30–4:00 | Restart persistence, logout | Stop app → start app → manager login → pet still there → logout |
| 4:00–4:30 | Recovery limitation, MySQL/HTTPS operator requirements | Show `restore_report.md`, `access_control.sql`, note DBA steps |

All test data: `week17-reader` / `week17-manager`, microchips `W17-*`, emails `*.example.test`. No real credentials exposed.