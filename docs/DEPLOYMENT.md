# Deployment

Target: Render (Docker web service, free plan) + Supabase PostgreSQL + Supabase Storage (S3) for
covers. Everything is described in `render.yaml` (repo root) and `backend/Dockerfile`.

## 1. Database (Supabase)
1. Create a project. Copy the **Session pooler** connection string (port 5432, IPv4).
2. Use it as `DB_URL` with `?sslmode=require`.

## 2. Cover storage (Supabase Storage, S3 protocol)
1. Create a public bucket `covers`.
2. Storage → S3 connection: create access keys.
3. Set `COVERS_DISK=s3`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_DEFAULT_REGION`
   (project region), `AWS_BUCKET=covers`, `AWS_ENDPOINT=https://<ref>.supabase.co/storage/v1/s3`,
   `AWS_URL=https://<ref>.supabase.co/storage/v1/object/public/covers`, `AWS_USE_PATH_STYLE_ENDPOINT=true`.
   Render's free disk is wiped on every deploy, so `public` disk is local-only.

## 3. Render
1. New → Blueprint → this repository. Render reads `render.yaml`.
2. Fill the `sync: false` variables: `APP_KEY` (`php artisan key:generate --show` locally),
   `APP_URL` (the onrender.com URL or your domain), `DB_URL`, storage keys, `LIBRARY_CRON_TOKEN`
   (a long random string).
3. First deploy runs migrations automatically (`docker/start.sh`).
4. Seed the catalogue once from the Render shell: `php artisan db:seed --class=CatalogSeeder --force`
   (imports real records from Open Library and three public-domain books).
5. Create the first admin: `php artisan library:admin you@example.com` (asks for the password).

## 4. Scheduler
Render free has no cron. `.github/workflows/library-cron.yml` calls `POST /internal/cron` hourly.
Set repository variable `LIBRARY_URL` and secret `LIBRARY_CRON_TOKEN` (same value as on Render).
On a paid host, run `php artisan schedule:work` instead.

## 5. Email (optional)
Set `MAIL_MAILER=smtp` and `MAIL_*`, then `LIBRARY_MAIL_NOTIFICATIONS=true`. Password reset also
needs mail.

## 6. Domain and HTTPS
Add the custom domain in Render; HTTPS is automatic. Update `APP_URL`. Production forces HTTPS
URLs (`AppServiceProvider`) and secure cookies (`SESSION_SECURE_COOKIE=true`).

## 7. Logs, errors, backups
- Logs: `LOG_CHANNEL=stderr` → Render logs.
- Error monitoring: add Sentry (`sentry/sentry-laravel`) with `SENTRY_LARAVEL_DSN` when needed.
- Backups: Supabase daily backups (free plan keeps 7 days on paid tiers only — export with
  `pg_dump` on a schedule if the data matters).

## 8. Flutter
Build with the production API URL:
`flutter build apk --release --dart-define=API_BASE_URL=https://<host>/api/v1`.
See `FLUTTER_INTEGRATION.md`. Release signing needs your own keystore (currently debug-signed).

## 9. Free plan limits
The web service sleeps after 15 minutes idle (first request ~1 minute). Fine for a demo; use a
paid instance for real users.
