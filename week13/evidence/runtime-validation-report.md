# Runtime Validation Report

**Generated:** 2026-12-06  
**Target:** `C:\Users\User\WEBDEV2`  
**Configured target:** MySQL on port 3307, database `week13`.  
**Captured live validation:** MySQL Server 8.0.46 on port 3307, database `week13`.

## Summary

| Step | Status | Exit code | Details |
|---|---|---:|---|
| Startup | PASS | 1 (intentional stop) | `.\mvnw.cmd spring-boot:run`; started in 4.369 seconds, Hibernate validated MySQL, and `GET /api/pets?page=0&size=20` returned HTTP 200. The server was then stopped after validation. |
| Integration tests | PASS | 0 | `.\mvnw.cmd test`; 6 passed, 0 failures, 0 errors, 0 skipped. The suite uses its isolated H2 test database. |
| MySQL application read | PASS | 0 | Four API rows matched the ordered SQL result field-for-field; the required `MYSQL_PASSWORD` environment setting was verified. |
| Constraint and view checks | PASS | expected rejection codes | Duplicate microchip returned MySQL 1062; invalid FK returned 1452. View output changed from fee 650.00 to 651.00 after a base-row update and returned to 650.00 after rollback; the LEFT JOIN also returned a pet with NULL visit fields. |
| API delete protection | PASS | 0 (evidence recheck) | Deleting a pet with visit history returned HTTP 409; a follow-up GET returned HTTP 200 and the row remained. |
| Browser E2E | N/A | n/a | The application is a JSON REST API with no rendered HTML interface. |

## Environment and gaps

- Docker: unavailable; `docker` command not found.
- Node.js: unavailable; `node` command not found. Playwright was not applicable because this project exposes an API without a browser UI.
- Infrastructure: used the local MySQL 8.0.46 server on port 3307 for schema, seed, view, constraint, and live application checks. The automated integration suite remains H2-based; the separate live API check confirms the MySQL connection.
- No password or connection string was written to evidence or source control. The password was supplied only through local process environment.

## Verification notes

The delete-conflict response was HTTP 409 and the follow-up GET returned HTTP 200. An initial assertion used the wrong HTTP reason phrase/JSON matching; the saved evidence was rechecked with the actual response format. The app process was stopped intentionally after validation; Maven reports exit code 1 when its running server process is terminated, rather than a clean goal completion.

## Verdict

```text
environment:
  docker: UNAVAILABLE — docker command not found
  node: UNAVAILABLE — node command not found
  playwright: NOT APPLICABLE — API-only application, no browser UI
  infra-tier: PRIMARY(local MySQL 8.0.46 on port 3307) — live server used for validation
  browser-tier: SKIPPED — no rendered HTML interface
startup: PASS — .\mvnw.cmd spring-boot:run; readiness GET returned HTTP 200
integration: PASS — exit_code: 0; passed: 6, failed: 0, skipped: 0; H2 test database
e2e: PASS — exit_code: 0; API read against MySQL returned four SQL-matching rows; no browser UI
overall: PASS — schema, constraints, live view, automated tests, and MySQL-backed API read verified on port 3307
```
