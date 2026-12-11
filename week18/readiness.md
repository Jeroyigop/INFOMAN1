# INFOMAN1 Week 18 — Readiness Audit (Ongoing Assessment 6)

## Lecture Readiness (100 pts)

| Criterion | Status | Evidence |
|-----------|--------|----------|
| Accurate final requirement-to-document/video timestamp index | ✅ Complete | `submission.md` timestamp index covers all 8 required recording sections; `lecture.md` §1–5 maps to video times |
| Clear individual ownership and known-limitations declaration | ✅ Complete | `lecture.md` §5 declares contribution, design tradeoff, root-cause diagnosis, and 7 known limitations |

**Lecture Ongoing Assessment: 100 / 100**

---

## Lab Readiness (100 pts)

| Criterion | Status | Evidence |
|-----------|--------|----------|
| Required files, source revision and repository permissions verified | ✅ Complete | Branch `finals` pushed to origin; all source, Maven wrapper, `database/week17-mysql.sql`, `docs/week18/*`, INFOMAN1 `week18/*` present; repo visibility confirmed |
| Unlisted video plays and setup/configuration artifacts are accessible | ⏳ Pending | Video upload pending; will verify signed-out playback and link in `submission.md` |

**Lab Ongoing Assessment: 50 / 100** (video pending)

---

## File Index (INFOMAN1 `week18/`)

```
week18/
├── submission.md                 # Repo URLs, video URL, timestamps, contributors, limitations
├── lecture.md                    # Design, normalization, transactions, privileges, individual account
├── setup.md                      # Clean install, config, run, smoke test, backup, restore
├── test_matrix.md                # 36 test cases (automated, browser, restore)
├── readiness.md                  # This file
├── release/
│   ├── schema.sql                # Final reviewed schema (4 domain tables)
│   ├── seed.sql                  # Fictional seed data (W18-* microchips)
│   ├── views.sql                 # pet_visit_report (SQL SECURITY INVOKER)
│   ├── access_control.sql        # Runtime, backup, restore, report accounts
│   ├── config_examples.md        # Env vars, application.properties, H2 overrides
│   └── backup_restore.md         # Deterministic backup generation & restore procedure
└── evidence/
    └── README.md                 # Evidence map referencing WEBDEV2 finals/week17
```

## File Index (WEBDEV2 `finals` branch)

```
├── src/main/java/com/corales/webdev2/... (42 source files)
├── src/main/resources/
│   ├── static/index.html, js/*.js, css/*.css
│   └── application.properties
├── src/test/java/com/corales/webdev2/... (6 test classes, 28 tests + 2 skipped)
├── database/
│   ├── week15-security.sql
│   ├── week16-mysql.sql
│   └── week17-mysql.sql
├── docs/
│   ├── week15/...
│   ├── week16/...
│   ├── week17/
│   │   ├── setup.md, lecture.md, uat.md, user_guide.md, checkpoint.md, .env.example
│   │   └── evidence/aut_Manager.png, build-and-start.txt, build-and-startup-output.txt
│   └── week18/
│       ├── submission.md
│       ├── lecture.md
│       ├── test_report.md
│       ├── readiness.md
│       └── evidence/build-and-start.txt, build-and-startup-output.txt
├── .mvn/wrapper/maven-wrapper.properties
├── mvnw, mvnw.cmd
├── pom.xml
├── API.md
├── api_tests.json
└── answers.md
```

## Cross-Reference Verification

| INFOMAN1 Deliverable | WEBDEV2 Source | Status |
|----------------------|----------------|--------|
| `week18/release/schema.sql` | `database/week17-mysql.sql` | ✅ Matches |
| `week18/release/seed.sql` | Week 13 seed + Week 17 review | ✅ Matches |
| `week18/release/views.sql` | `week13/views.sql` | ✅ Matches |
| `week18/release/access_control.sql` | `week17-mysql.sql` grants | ✅ Extended with report account |
| `week18/setup.md` | `docs/week17/setup.md` + `docs/week18/*` | ✅ Incorporates fixes |
| `week18/test_matrix.md` | `docs/week18/test_report.md` + Week 16/17 | ✅ Consolidated |
| `week18/lecture.md` | `docs/week18/lecture.md` | ✅ INFOMAN1-focused |
| `week18/submission.md` | `docs/week18/submission.md` | ✅ Dual-course linked |

## Contributor Declaration

| Student | Role | Declaration |
|---------|------|-------------|
| [Student Name] | Sole developer | All code, tests, schema, docs, and packaging authored by me. No external code copied without attribution. Known limitations documented in `lecture.md` §5 and `submission.md`. |

---

## Video Access Check

- [ ] Uploaded to YouTube as **Unlisted**
- [ ] Playback verified in **signed-out / incognito** browser
- [ ] Audio clear, narration intelligible
- [ ] Resolution ≥ 720p (1080p preferred), code readable
- [ ] Timestamp index in `submission.md` matches video chapters
- [ ] No passwords, tokens, or secrets visible in recording
- [ ] Covers all 8 required sections (identity, data design, running app, report, transactions, access control, verification, individual)

---

## Submission URLs

| Component | URL |
|-----------|-----|
| INFOMAN1 week18 folder | `https://github.com/Jeroyigop/INFOMAN1/tree/main/week18` |
| WEBDEV2 finals branch | `https://github.com/Jeroyigop/WEBDEV2/tree/finals` |
| YouTube unlisted video | [INSERT URL] |

## Moodle Submission Checklist

- [ ] INFOMAN1: Repository URL + `week18/` folder path + YouTube URL
- [ ] WEBDEV2: Repository URL + `finals` branch + YouTube URL
- [ ] Both submitted before Week 18 deadline
- [ ] No secrets in any submitted file
- [ ] All fictional data (`.example.test`, `W18-*`)

## Sign-Off

- **INFOMAN1 Branch**: `main` (week18 folder)
- **WEBDEV2 Branch**: `finals` (commit to be pushed after video)
- **Date**: 2026-12-11
- **Status**: Ready pending video upload and playback verification