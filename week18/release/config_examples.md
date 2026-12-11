# INFOMAN1 Week 18 — Final Configuration Examples (release/config_examples.md)

## Application Environment Variables (.env.example)

```bash
# Database connection (runtime account from access_control.sql)
MYSQL_DATABASE=webdev2_finals
MYSQL_USER=webdev2_finals_app
MYSQL_PASSWORD=replace_with_runtime_secret

# Bootstrap accounts (fictional; LocalAccountBootstrap creates/updates on startup)
APP_READER_USERNAME=finals-reader
APP_READER_PASSWORD=replace_with_12_plus_characters
APP_MANAGER_USERNAME=finals-manager
APP_MANAGER_PASSWORD=replace_with_12_plus_characters

# Session cookie: false for local HTTP, true for HTTPS behind proxy
SESSION_COOKIE_SECURE=false

# Forwarded headers: only 'framework' if trusted proxy terminates TLS
SERVER_FORWARD_HEADERS_STRATEGY=none

# CORS: empty for same-origin; or exactly one HTTPS origin for separate frontend
APP_CORS_ALLOWED_ORIGIN=
```

## Application Properties (Spring Boot)

```properties
# application.properties (tracked; no secrets)
spring.application.name=webdev2

server.port=8080

# MySQL Database Configuration
spring.datasource.url=jdbc:mysql://localhost:3307/${MYSQL_DATABASE:webdev2_finals}
spring.datasource.username=${MYSQL_USER:webdev2_finals_app}
spring.datasource.password=${MYSQL_PASSWORD}
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver

# JPA and Hibernate Configuration
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=false
spring.jpa.properties.hibernate.format_sql=true
spring.jpa.open-in-view=false

# Server-side session cookie and expiry
server.servlet.session.timeout=30m
server.servlet.session.cookie.http-only=true
server.servlet.session.cookie.same-site=strict
server.servlet.session.cookie.secure=${SESSION_COOKIE_SECURE:false}

# Local account bootstrap; passwords are encoded before storage
app.bootstrap.reader.username=${APP_READER_USERNAME:}
app.bootstrap.reader.password=${APP_READER_PASSWORD:}
app.bootstrap.manager.username=${APP_MANAGER_USERNAME:}
app.bootstrap.manager.password=${APP_MANAGER_PASSWORD:}
```

## H2 Local Rehearsal Overrides

```bash
# For local packaged rehearsal without MySQL
SPRING_DATASOURCE_URL=jdbc:h2:file:./finals-h2-db;MODE=MySQL;DB_CLOSE_ON_EXIT=FALSE
SPRING_DATASOURCE_USERNAME=sa
SPRING_DATASOURCE_PASSWORD=
SPRING_DATASOURCE_DRIVER_CLASS_NAME=org.h2.Driver
SPRING_JPA_DATABASE_PLATFORM=org.hibernate.dialect.H2Dialect
SPRING_JPA_HIBERNATE_DDL_AUTO=update

# Bootstrap accounts still needed
APP_READER_USERNAME=finals-reader
APP_READER_PASSWORD=FinalsTestPass123!
APP_MANAGER_USERNAME=finals-manager
APP_MANAGER_PASSWORD=FinalsTestPass123!
```

## Build & Run Commands

```powershell
# Clean build
.\mvnw.cmd clean verify

# MySQL production run (set env vars first)
java -jar .\target\webdev2-0.0.1-SNAPSHOT.jar

# H2 local rehearsal (set H2 env vars above)
java -jar .\target\webdev2-0.0.1-SNAPSHOT.jar
```

## Smoke Test Commands

```powershell
# Frontend served
curl.exe -i http://localhost:8080/

# Health check (public, proves DB connectivity)
curl.exe -i http://localhost:8080/api/health

# CSRF token (proves session/cookie works)
curl.exe -i http://localhost:8080/api/csrf

# Protected read without auth
curl.exe -i http://localhost:8080/api/pets
# Expected: HTTP 401
```