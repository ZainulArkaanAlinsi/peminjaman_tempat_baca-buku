# Deployment

Live setup (December 2026): a Render Docker web service plus a Render PostgreSQL 18 database, both
on the free plan and both declared in `render.yaml` (repo root) as one Blueprint with auto-sync.
`backend/Dockerfile` builds the image and `backend/docker/start.sh` boots it.

| What | Where |
|---|---|
| Website, PWA, admin, API | https://buku-siap-pinjam-gos7.onrender.com (API under `/api/v1`) |
| Flutter web build | https://zainularkaanalinsi.github.io/peminjaman_tempat_baca-buku/ (GitHub Pages) |
| Android APK | GitHub Releases (`v2.0.0` is the latest) |

## 1. Render Blueprint
1. Render → New → Blueprint → this repository. Render reads `render.yaml` and creates the web
   service and the `buku-siap-pinjam-db` database.
2. `DB_URL` is wired from the database (`fromDatabase` → `connectionString`); there is no database
   password to copy. `DB_SEARCH_PATH=public`.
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
- Backups: the free Render database has no backups. Export with `pg_dump` if the data matters.

## 8. Flutter
- GitHub Pages: `.github/workflows/deploy-web.yml` builds with
  `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`.
- Android:
  `flutter build apk --release --android-skip-build-dependency-validation --dart-define=API_BASE_URL=https://buku-siap-pinjam-gos7.onrender.com/api/v1`.
  The skip flag is needed until the Android Kotlin plugin is raised to ≥ 2.2.20. The APK is
  debug-signed; Play Store needs your own keystore.

See `FLUTTER_INTEGRATION.md`.

## 9. Free plan limits
- **The free database expires on 2027-01-09.** Before then, upgrade it or move the data
  (`pg_dump` / `pg_restore`) to another host and point `DB_URL` there.
- The web service sleeps after 15 minutes idle (first request takes about a minute).
- Fine for a demo; use paid instances for real users.
