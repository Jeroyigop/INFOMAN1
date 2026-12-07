# INFOMAN1 Week 15 — Database Accounts and Least Privilege

## Database identity versus application user

The pet clinic currently exposes an API and a browser form but does not implement end-user authentication. A person using that application is not a MySQL account. When Spring Boot connects, every database operation is performed as the single backend identity supplied by `MYSQL_USER` and `MYSQL_PASSWORD`. If application sign-in is added later, application roles must authorize people separately; hiding a button does not grant or deny database privileges.

The responsibilities are separated:

- **Maintainer:** the existing authorized local MySQL administrator installs the schema and report view, provisions accounts, and performs migrations. No new maintainer account or root credential is stored in the application.
- **Runtime:** `capstone_app` connects from `localhost` and performs only application CRUD against the tables required by the API.
- **Reporting:** `capstone_report` connects from `localhost` and can read only the approved `pet_visit_report` view. It cannot read base tables or write.
- **Application end user:** interacts through the API/form; the backend—not the browser—holds the runtime database credentials.

## Permission matrix

| Identity | `pet` | `pet_owner` | `vet_visit` | `pet_visit_report` | Schema DDL / account admin |
|---|---|---|---|---|---|
| Existing local maintainer | As required for maintenance | As required for maintenance | As required for maintenance | Create/replace view | Yes, only for authorized setup/migrations |
| `capstone_app`@`localhost` | SELECT, INSERT, UPDATE, DELETE | SELECT, INSERT, UPDATE, DELETE | SELECT, INSERT | None | None |
| `capstone_report`@`localhost` | None | None | None | SELECT only | None |
| Human application user | No direct MySQL account | No direct MySQL account | No direct MySQL account | No direct MySQL account | Not applicable |

The runtime API supports pet and owner create/read/update/delete, so those two tables need CRUD. The current intake workflow reads and inserts visit rows but has no visit update or delete endpoint, so the runtime account receives only SELECT and INSERT on `vet_visit`. Neither application account needs CREATE, ALTER, DROP, GRANT, or access to `mysql` system tables.

## Host scope and credential handling

The application connects to `localhost` on the local MySQL server, so the proposed identities are explicitly `'capstone_app'@'localhost'` and `'capstone_report'@'localhost'`. A MySQL account's host is part of its identity; it is not interchangeable with `%`. Confirm the matched identity with `CURRENT_USER()` from a fresh session. If the driver is deliberately changed to a remote host, authorize only that known host rather than broadening to `%`.

The password tokens in `access_control.sql` are placeholders. Make a local copy outside the repository, replace the tokens with independently generated strong values, run it only on an authorized disposable development server, and keep that copy out of Git. The application requires `MYSQL_USER` and `MYSQL_PASSWORD`; it no longer falls back to root. Never put a real secret in SQL committed to Git, shell history, screenshots, or browser code.

`CREATE USER IF NOT EXISTS` does not reset an existing account's password. If the account already exists, inspect its grants and use a deliberate, authorized password rotation process rather than silently replacing it. MySQL 8 applies `CREATE USER`, `GRANT`, and `REVOKE` directly; `FLUSH PRIVILEGES` is not required.

## View security

F1's `pet_visit_report` is `SQL SECURITY INVOKER`. That is appropriate when each caller should need privileges on the underlying tables, but it does not let a report user read the view while having no base-table access. Week 15's `report-view.sql` creates a narrower `SQL SECURITY DEFINER` view under the authorized maintainer. The report identity receives SELECT on that view alone; it receives no SELECT on `pet`, `pet_owner`, or `vet_visit`.

The view exposes pet name/species and visit facts plus the responsible owner's name, not microchip number, owner email, or phone. The definer must be a trusted schema maintainer with the required base-table SELECT rights. View security is not a substitute for review: changing the view's columns or definer can change what report users can see.

## Runtime schema ownership and diagnosis

The Week 14 local configuration allowed `MYSQL_USER` to default to `root`. That is a real least-privilege configuration defect: a missing runtime setting could silently use an administrative identity. Week 15 removes the default and requires `MYSQL_USER`; the password is also externalized. `spring.jpa.hibernate.ddl-auto=validate` remains in effect, so the runtime connection checks mappings but does not create, alter, or drop schema objects. The maintainer applies schema and view SQL separately.

Expected denial checks run in fresh sessions identified by `USER()`, `CURRENT_USER()`, and `DATABASE()`:

- `capstone_app` can perform the existing application CRUD, but a test `CREATE TABLE` is denied.
- `capstone_report` can select the approved view, but a base-table write is denied.
- After the maintainer revokes view SELECT, a newly opened report session cannot read the view. Restoring only that SELECT makes the report work again.

Capture actual outcomes in `evidence/`; do not present expected results as observed results. Account provisioning and live grant verification have not been run automatically against the local server.
