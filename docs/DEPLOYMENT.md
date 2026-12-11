# Deployment

Live setup (since 2026-12-11): a Render Docker web service (free plan, `render.yaml` Blueprint with
auto-sync) plus a Supabase Postgres database (free plan, project `elibro`, schema and role `bsp`).
`backend/Dockerfile` builds the image and `backend/docker/start.sh` boots it.

| What | Where |
|---|---|
| Website, PWA, admin, API | https://buku-siap-pinjam-gos7.onrender.com (API under `/api/v1`) |
| Flutter web build | https://zainularkaanalinsi.github.io/peminjaman_tempat_baca-buku/ (GitHub Pages) |
| Android APK | GitHub Releases (`v2.0.0` is the latest) |

## 1. Render Blueprint
1. Render → New → Blueprint → this repository. Render reads `render.yaml` and creates the web
   service. (`render.yaml` still declares the old Render database `buku-siap-pinjam-db`; it is
   unused and expires on 2027-01-09.)
2. Database: Supabase, session pooler on port 5432 (`aws-1-us-west-1.pooler.supabase.com`; the
   `aws-0` host does not work for this project). Role `bsp` owns schema `bsp` and cannot write to
   other schemas in the project. To set a password without typing one, run this in the Supabase
   SQL Editor; it sets a random password and returns the full URL:
   ```sql
   create or replace function pg_temp.bsp_reset() returns text language plpgsql as $$
   declare pw text := encode(extensions.gen_random_bytes(18), 'hex');
   begin
     execute format('alter role bsp with password %L', pw);
     return 'postgresql://bsp.<project-ref>:' || pw || '@aws-1-us-west-1.pooler.supabase.com:5432/postgres';
   end $$;
   select pg_temp.bsp_reset() as db_url;
   ```
   Paste the result into `DB_URL` and set `DB_SEARCH_PATH=bsp` in the Render dashboard (both are
   `sync: false`), then deploy. Running it again rotates the password.
3. `APP_KEY` and `LIBRARY_CRON_TOKEN` use `generateValue`. Render's key has no `base64:` prefix;
   `start.sh` adds it.
4. Set the `sync: false` variables in the dashboard: `APP_URL` (the onrender.com URL or your
   domain) and, only if you use S3 covers, the `AWS_*` keys.
5. Set `LIBRARY_ADMIN_EMAILS` in the dashboard (comma-separated). It is kept out of the repo on
   purpose. Those accounts become admins on the next boot once they have registered.

Every push to `main` redeploys automatically.

## 2. What happens on boot (`docker/start.sh`)
1. Adds the `base64:` prefix to `APP_KEY` when missing.
2. `config:cache`, `route:cache`, `view:cache`, `migrate --force`, `storage:link`.
3. `php artisan library:bootstrap` in the background. It is idempotent:
   - creates the default library settings;
   - promotes registered users listed in `LIBRARY_ADMIN_EMAILS` to admin (verified email,
     audit log entry `member.promoted`);
   - imports the starter catalogue (Open Library records plus public-domain texts) only while the
     catalogue has fewer than 40 books.
4. Runs `loans:maintain` once, then every hour while the instance is awake.
5. Serves the app with `php artisan serve` on `$PORT`.

Manual alternative for the first admin, from the Render shell:
`php artisan library:admin you@example.com` (asks for the password).

## 3. Scheduler
Render free has no cron. `.github/workflows/library-cron.yml` runs hourly:
- with the `LIBRARY_CRON_TOKEN` secret set (same value as on Render), it calls
  `POST /internal/cron`;
- without it, it only wakes the instance through `/up`, and `start.sh` runs `loans:maintain`.

The workflow needs the repository variable `LIBRARY_URL`. On a paid host, run
`php artisan schedule:work` instead.

## 4. Covers
`COVERS_DISK=public` today. The free instance has no persistent disk, so covers uploaded in the
admin are lost on the next deploy. Imported books use Open Library cover URLs, which are not
affected. To keep uploads, use an S3-compatible bucket (for example Supabase Storage):
`COVERS_DISK=s3`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_DEFAULT_REGION`,
`AWS_BUCKET`, `AWS_ENDPOINT`, `AWS_URL`, `AWS_USE_PATH_STYLE_ENDPOINT=true`.

## 5. Email (optional)
`MAIL_MAILER=log` today. Set `MAIL_MAILER=smtp` and `MAIL_*`, then
`LIBRARY_MAIL_NOTIFICATIONS=true`. Password reset also needs mail.

## 6. Domain and HTTPS
Add the custom domain in Render; HTTPS is automatic. Update `APP_URL`. Production forces HTTPS
URLs (`AppServiceProvider`) and secure cookies (`SESSION_SECURE_COOKIE=true`).

## 7. Logs, errors, backups
- Logs: `LOG_CHANNEL=stderr` → Render logs.
- Error monitoring: add Sentry (`sentry/sentry-laravel`) with `SENTRY_LARAVEL_DSN` when needed.
- Backups: do not rely on the free plan for backups. Export with `pg_dump` if the data matters.

## 8. Flutter
- GitHub Pages: `.github/workflows/deploy-web.yml` builds with
  `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`.
- Android:
  `flutter build apk --release --android-skip-build-dependency-validation --dart-define=API_BASE_URL=https://buku-siap-pinjam-gos7.onrender.com/api/v1`.
  The skip flag is needed until the Android Kotlin plugin is raised to ≥ 2.2.20. The APK is
  debug-signed; Play Store needs your own keystore.

See `FLUTTER_INTEGRATION.md`.

## 9. Free plan limits
- Supabase free projects pause after 7 days without database activity (restorable for 90 days).
  The hourly GitHub cron wakes the web service, which runs `loans:maintain` against the database,
  so the project stays active while that workflow runs.
- Supabase free allows two active projects per account and 500 MB per project; this app shares the
  `elibro` project with E-libro.
- The old Render database (`buku-siap-pinjam-db`) is unused and expires on 2027-01-09.
- The web service sleeps after 15 minutes idle (first request takes about a minute).
- Fine for a demo; use paid instances for real users.
