# Week 18 Evidence

This directory references evidence from the WEBDEV2 `finals` branch and INFOMAN1 week18 deliverables.

## Automated Test Evidence (WEBDEV2 `finals` branch)

| File | Location | Description |
|------|----------|-------------|
| `build-and-start.txt` | `WEBDEV2/docs/week18/evidence/` | Maven clean verify output (BUILD SUCCESS, 28 tests passed) |
| `build-and-startup-output.txt` | `WEBDEV2/docs/week18/evidence/` | Packaged JAR startup logs, smoke test results |

## Browser Acceptance Evidence (WEBDEV2 `week17` branch)

| File | Location | Description |
|------|----------|-------------|
| `aut_Manager.png` | `WEBDEV2/docs/week17/evidence/` | Manager login screenshot |
| `build-and-start.txt` | `WEBDEV2/docs/week17/evidence/` | Build and startup verification |
| `build-and-startup-output.txt` | `WEBDEV2/docs/week17/evidence/` | Detailed startup logs |

## Database Verification Evidence (INFOMAN1 `week18`)

| File | Location | Description |
|------|----------|-------------|
| `schema.sql` | `week18/release/` | Final reviewed schema |
| `seed.sql` | `week18/release/` | Fictional seed data |
| `views.sql` | `week18/release/` | `pet_visit_report` view |
| `access_control.sql` | `week18/release/` | Runtime, backup, restore, report accounts |
| `backup_restore.md` | `week18/release/` | Deterministic backup generation & restore procedure |
| `config_examples.md` | `week18/release/` | Environment variables, application.properties, H2 overrides |

## Restore Verification (INFOMAN1 `week17` → `week18`)

| File | Location | Description |
|------|----------|-------------|
| `restore_report.md` | `week17/` | Source→target restore verification (counts, view, constraints, app) |
| `setup.md` | `week18/` | Final setup with restore steps incorporated |

## Test Matrix & Reports

| File | Location | Description |
|------|----------|-------------|
| `test_matrix.md` | `week18/` | Final 36 test cases (28 automated + 8 browser + 5 restore) |
| `test_report.md` | `WEBDEV2/docs/week18/` | Executed test results summary |
| `lecture.md` | `week18/` | Design, transaction, privilege, individual account |

## Video Evidence

- **YouTube Unlisted**: [INSERT URL IN submission.md]
- **Timestamp Index**: In `submission.md`
- **Verified**: Signed-out playback confirmed

## Notes

- All screenshots captured on isolated H2 database with fictional accounts
- No passwords, cookies, CSRF tokens, or password hashes visible in evidence
- MySQL integration tests (M1, M2) source complete; skipped in CI (require disposable MySQL)
- H2 rehearsal proves application logic; MySQL constraint/privilege behavior verified manually
- Backup generated deterministically from seed-only state (`backup_from_seed.sql`)