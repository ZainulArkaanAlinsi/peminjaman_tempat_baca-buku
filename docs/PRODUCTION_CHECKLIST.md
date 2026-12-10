# Production checklist

- [ ] `APP_ENV=production`, `APP_DEBUG=false`, `APP_KEY` set, `APP_URL` is the HTTPS URL
- [ ] `DB_URL` uses SSL; migrations ran on deploy
- [ ] `COVERS_DISK=s3` with a public bucket; test one cover upload
- [ ] First admin created with `php artisan library:admin`; no local seed accounts (they are only created when `APP_ENV=local`)
- [ ] Catalogue seeded or imported; every book has at least one copy
- [ ] `LIBRARY_CRON_TOKEN` set on Render and in GitHub (secret) + `LIBRARY_URL` variable; run the "Library scheduler" workflow once manually
- [ ] Mail configured if password reset / email notifications are wanted
- [ ] `/up`, `/sitemap.xml`, `/robots.txt` respond; `/admin` returns 403 for members
- [ ] Backend CI green (SQLite + PostgreSQL tests, `composer audit`)
- [ ] Flutter release built with the production `API_BASE_URL` and a release keystore
- [ ] Privacy policy and terms reviewed by the library owner
- [ ] Backups scheduled
