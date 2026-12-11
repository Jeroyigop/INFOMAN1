# INFOMAN1 Week 17 — Release Execution Order

## File execution sequence

Run in this exact order on a NEW empty MySQL database:

```sql
-- 1. Schema (tables, constraints)
SOURCE C:/Users/User/INFOMAN1/week17/release/schema.sql;

-- 2. Seed data (fictional, fixed IDs)
SOURCE C:/Users/User/INFOMAN1/week17/release/seed.sql;

-- 3. Views (pet_visit_report)
SOURCE C:/Users/User/INFOMAN1/week17/release/views.sql;

-- 4. Access control (runtime, backup, restore accounts)
SOURCE C:/Users/User/INFOMAN1/week17/release/access_control.sql;
```

## Prerequisites

- MySQL 8.0.16+ (tested on 8.0.46)
- DBA credentials (root or equivalent) for steps 1–4
- Disposable database name: `webdev2_week17_release` (or your chosen name; update `USE` statements and `access_control.sql` accordingly)

## Critical rules

1. **Never run on a database containing real data**. The seed uses fixed IDs and will fail or corrupt existing data.
2. **Replace all password placeholders** in `access_control.sql` before execution. Use strong local secrets (12+ characters).
3. **Do not commit real passwords** to Git. The tracked files contain `REPLACE_WITH_*` placeholders only.
4. **Execution is idempotent for schema/views/access_control** (uses `CREATE IF NOT EXISTS`, `DROP USER IF EXISTS`, `CREATE OR REPLACE VIEW`). Seed is NOT idempotent — run once on empty schema.
5. **After execution**, verify with the queries at the end of each SQL file.

## Environment variable mapping

After database setup, configure the application runtime:

| Variable | Value (example) |
|----------|-----------------|
| `MYSQL_DATABASE` | `webdev2_week17_release` |
| `MYSQL_USER` | `webdev2_week17_app` |
| `MYSQL_PASSWORD` | (the runtime secret from access_control.sql) |
| `APP_READER_USERNAME` | `week17-reader` |
| `APP_READER_PASSWORD` | (12+ chars, set at runtime via bootstrap) |
| `APP_MANAGER_USERNAME` | `week17-manager` |
| `APP_MANAGER_PASSWORD` | (12+ chars, set at runtime via bootstrap) |

## Verification checklist

- [ ] `SELECT COUNT(*) FROM pet;` → 4
- [ ] `SELECT COUNT(*) FROM pet_owner;` → 3
- [ ] `SELECT COUNT(*) FROM vet_visit;` → 4
- [ ] `SELECT COUNT(*) FROM app_user;` → 2
- [ ] `SELECT COUNT(*) FROM pet_visit_report;` → 5
- [ ] `SHOW GRANTS FOR 'webdev2_week17_app'@'localhost';` → only SELECT, INSERT, UPDATE, DELETE
- [ ] Application starts with `ddl-auto=validate` and connects successfully

## Migration history (if applicable)

No additive migrations were required in Weeks 13–17. The schema has been stable since Week 13. If a future migration is needed, it would be added as a numbered file (e.g., `migration_001_add_index.sql`) with preconditions and ordering documented here.