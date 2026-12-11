# Week 16 Evidence

Browser acceptance screenshots from WEBDEV2 `week16` branch (`docs/week16/evidence/`).

## Available screenshots (7/8)

| File | Scenario | Test Matrix ID |
|------|----------|----------------|
| `uat-01-manager-login-session.png` | Manager login establishes session | B1 |
| `uat-02-filter-pagination.png` | Pet list loads with filter/pagination | B2 |
| `uat-03-create-pets.png` | Create pet via UI | B3 |
| `uat-04-update-pets.png` | Update pet via UI | B4 |
| `uat-05-delete-success.png` | Delete success (pet with no visits) | B5 (success) |
| `uat-07-reader-readonly.png` | Reader role: manager sections hidden | B7 |
| `uat-08-mobile-keyboard.png` | Atomic new-patient intake via UI | B8 |

## Missing screenshots (not in git history)

- `uat-06-validation-error.png` — Browser validation blocking invalid form (B6). Not committed due to PII in original capture; needs sanitized recapture.
- `uat-05-delete-conflict.png` — Delete blocked by visit history (B5 conflict). Not committed due to PII; the success screenshot `uat-05-delete-success.png` covers the delete dialog UI.

## Notes

- All screenshots captured on isolated H2 database with fictional accounts (`week16-reader`, `week16-manager`).
- No passwords, cookies, CSRF tokens, or password hashes visible.
- Maven test results (`target/surefire-reports/`) generated locally; not committed.
- MySQL integration tests (M1, M2) skipped in this environment — require disposable MySQL with `W16_MYSQL_URL` env vars.

See `test_matrix.md` for full test case details and `checkpoint.md` for acceptance summary.