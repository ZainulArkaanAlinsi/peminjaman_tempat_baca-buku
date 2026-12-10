# Buku Siap Pinjam

Digital library and physical book borrowing: one Laravel backend, one PostgreSQL database, three
clients (website with PWA, admin dashboard, Flutter app).

| Part | Path | Stack |
|---|---|---|
| Website + PWA + admin dashboard + REST API | `backend/` | Laravel 12, Inertia 2, React 19, TypeScript, Tailwind 4, Sanctum |
| Mobile app (Android, iOS) | repo root (`lib/`) | Flutter 3.44, GetX |

## Live

| What | Link |
|---|---|
| Website, admin (`/admin`), API (`/api/v1`) | https://buku-siap-pinjam-gos7.onrender.com |
| Flutter web build | https://zainularkaanalinsi.github.io/peminjaman_tempat_baca-buku/ |
| Android APK v2.0.0 | [GitHub Releases](https://github.com/ZainulArkaanAlinsi/peminjaman_tempat_baca-buku/releases/latest) |

Hosted on Render's free plan: the first request after 15 minutes idle takes about a minute, and the
free database expires on 2027-01-09. See `docs/DEPLOYMENT.md`.

## Design

iOS-style on every surface: grouped light background, white cells, Large Titles, glass navigation
bars, one forest-green tint and generated cloth-style book covers. The website and admin have light
and dark mode (Settings → Tampilan); the Flutter app uses the same look in light mode.

## Run locally

```bash
cd backend
composer install && npm install
cp .env.example .env && php artisan key:generate   # SQLite by default
php artisan migrate --seed                          # real catalogue from Open Library
composer run dev                                    # http://127.0.0.1:8000
```

Local seed accounts (local environment only, password `password`): `admin@bukusiappinjam.test`
(admin) and `anggota@bukusiappinjam.test` (member).

Flutter, against the local backend from the Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Release APK against production:

```bash
flutter build apk --release --android-skip-build-dependency-validation \
  --dart-define=API_BASE_URL=https://buku-siap-pinjam-gos7.onrender.com/api/v1
```

## Tests

```bash
cd backend && php artisan test     # 65 tests (CI also runs them on PostgreSQL)
flutter test                       # 42 tests
```

## Docs
`docs/PROJECT_AUDIT.md`, `SYSTEM_ARCHITECTURE.md`, `DATABASE_DESIGN.md`, `API_SPECIFICATION.md`,
`FEATURE_MATRIX.md`, `DEPLOYMENT.md`, `ADMIN_GUIDE.md`, `USER_GUIDE.md`, `FLUTTER_INTEGRATION.md`,
`PWA_GUIDE.md`, `PRODUCTION_CHECKLIST.md`.
