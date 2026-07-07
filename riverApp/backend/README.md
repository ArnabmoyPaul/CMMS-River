# CMMS RIVER API

Express 5 + MySQL 8 backend for the Flutter field-reporting app.

## Run

```
npm install
npm start          # http://localhost:3000
```

DB defaults: `cmms_user` / `cmms_river_dev` on `localhost/cmms_river`.
Override with env vars: `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`, `PORT`.

## One-time setup

```
mysql -u root -p < schema.sql
mysql -u root -p -e "CREATE USER IF NOT EXISTS 'cmms_user'@'localhost' IDENTIFIED BY 'cmms_river_dev'; GRANT SELECT, INSERT, UPDATE, DELETE ON cmms_river.* TO 'cmms_user'@'localhost';"
```

Demo login: `mis.river` / PIN `1234`.

## Endpoints

- `POST /api/auth/login` — `{username, pin}` → user (401 on bad PIN; no JWT yet)
- `GET  /api/shelters?search=&limit=`
- `GET  /api/major-tasks`
- `GET  /api/sub-tasks?majorTaskId=` (omit param for all)
- `POST /api/reports` — multipart: report fields + `photos[]` + `caption_N`; idempotent on `report_uuid`
- `GET  /api/comments/hq?user_id=`
- `GET  /uploads/...` — uploaded photos, statically served
