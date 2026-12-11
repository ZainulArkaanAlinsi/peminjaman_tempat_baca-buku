# Production checklist

Ticked items were verified on the live Render deployment in December 2026.

- [x] `APP_ENV=production`, `APP_DEBUG=false`, `APP_KEY` set, `APP_URL` is the HTTPS URL
- [x] `DB_URL` points at Supabase (schema `bsp`); migrations run on every deploy
- [x] First admin promoted through `LIBRARY_ADMIN_EMAILS` (checked in the database); no local seed accounts (they are only created when `APP_ENV=local`)
- [x] Catalogue imported; every book has at least one copy
- [x] `/up`, `/sitemap.xml`, `/robots.txt` respond; error pages (404) render
- [x] Backend CI green (SQLite + PostgreSQL tests, `composer audit`)
- [x] Hourly loan maintenance: `start.sh` loop plus the "Library scheduler" workflow (`LIBRARY_URL` variable)
- [ ] `/admin` returns 403 for members on production (covered by Pest, not checked live)
- [ ] Persistent covers: `COVERS_DISK=s3` with a public bucket; test one upload
- [ ] Mail configured if password reset / email notifications are wanted
- [x] Database moved off the expiring Render free plan to Supabase (2026-12-11)
- [ ] Delete the unused Render database `buku-siap-pinjam-db` and its `render.yaml` block
- [ ] Backups scheduled (`pg_dump`)
- [ ] Flutter release signed with your own keystore (current APK is debug-signed)
- [ ] Privacy policy and terms reviewed by the library owner
