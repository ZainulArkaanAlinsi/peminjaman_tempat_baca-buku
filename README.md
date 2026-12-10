# Buku Siap Pinjam

Digital library and physical book borrowing: one Laravel backend, one PostgreSQL database, three
clients.

| Part | Path | Stack |
|---|---|---|
| Website + PWA + admin dashboard + REST API | `backend/` | Laravel 12, Inertia 2, React 19, TypeScript, Tailwind 4, Sanctum |
| Mobile app (Android, iOS) | repo root (`lib/`) | Flutter 3.44, GetX |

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

## Tests

```bash
cd backend && php artisan test     # 62 tests
flutter test                       # app tests
```

## Docs
`docs/PROJECT_AUDIT.md`, `SYSTEM_ARCHITECTURE.md`, `DATABASE_DESIGN.md`, `API_SPECIFICATION.md`,
`FEATURE_MATRIX.md`, `DEPLOYMENT.md`, `ADMIN_GUIDE.md`, `USER_GUIDE.md`, `FLUTTER_INTEGRATION.md`,
`PWA_GUIDE.md`, `PRODUCTION_CHECKLIST.md`.
