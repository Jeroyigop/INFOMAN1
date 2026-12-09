# Week 15 evidence capture record

Use this file to record actual local results after running the checks. The values below are prompts, not evidence. Do not paste passwords, password hashes, or credential-bearing connection strings.

## Environment

- MySQL version: `8.0.46` (shown by the MySQL client)
- Server endpoint: `localhost:3307` (connection succeeded)
- Database: `week14_lab` (exists; 4 pets, 4 owners, and 3 visits were present before the Week 15 checks)
- Runtime account matched by `CURRENT_USER()`: `capstone_app`@`localhost` (verified in `runtime-account-identity-and-grants.png`)
- Report account matched by `CURRENT_USER()`: `capstone_report`@`localhost` (verified in `report-account-identity-and-grants.png`)
- Application branch / start result: User reported that the application is working; branch and persisted CRUD evidence were not confirmed here.

## Results

| Test | Identity and input | Expected result | Actual result / redacted error | Screenshot or output file |
|---|---|---|---|---|
| Runtime application CRUD | `capstone_app`; Pet and Owner form operations | Create/read/update/delete persists | Not independently confirmed in this evidence set. Complete with the capture steps in `screenshot-checklist.md`. | Pending |
| Runtime schema denial | `capstone_app`; test `CREATE TABLE` | Access denied | Observed: CREATE TABLE denied with MySQL error 1142. | `runtime-ddl-denied.png` |
| Approved report read | `capstone_report`; SELECT report view | Rows returned | Observed: query succeeded and returned 4 rows, both before revoking and after restoring the grant. | `report-view-read-allowed.png`; `report-view-restored.png` |
| Base-table read/write denial | `capstone_report`; SELECT/UPDATE base table | Access denied | Observed: SELECT and UPDATE were denied with MySQL error 1142. | `report-base-table-read-denied.png`; `report-base-table-update-denied.png` |
| Revoke and restore | Maintainer REVOKE/GRANT; fresh report sessions | View read denied, then allowed | Observed: SELECT was denied with MySQL error 1142 after revoke; after restoring the grant, SELECT succeeded and returned 4 rows. | `report-view-revoked-denied.png`; `report-view-restored.png` |

Screenshots are saved in the `week15/` folder and referenced relative to this file. For each account screenshot, include `USER()`, `CURRENT_USER()`, `DATABASE()`, and `SHOW GRANTS`. Redact any accidental secrets before saving.
