# System architecture

## Overview

One repository, one backend, one database.

```
peminjaman_tempat_baca-buku/
├── lib/, test/, android/, ios/ ...   Flutter app (Android, iOS)
├── backend/                          Laravel 12 modular monolith
│   ├── app/Domain/...                business logic (loans, inventory)
│   ├── routes/web.php                website + admin (Inertia, session auth)
│   ├── routes/api.php                /api/v1 (Sanctum tokens, used by Flutter)
│   └── resources/js/                 React + TypeScript pages (public site, account, admin)
└── docs/
```

| Client | Talks to | Auth |
|---|---|---|
| Public website / PWA | `backend` web routes (Inertia) | Session cookie + CSRF |
| Admin dashboard | `backend` `/admin/*` (Inertia) | Session cookie, `admin` role, policies |
| Flutter app | `backend` `/api/v1/*` (JSON) | Sanctum personal access token |

Both the web controllers and the API controllers call the same service classes
(`LoanService`, `InventoryService`), so business rules exist once.

## Key decisions

- **Laravel 12 + Inertia + React + TypeScript** for website and admin: one deployable app,
  server-side routing, typed pages, no separate SPA API layer for the web.
- **PostgreSQL** (Supabase, free tier). The schema uses only portable Laravel column types, so
  MySQL 8 also works; tests run on SQLite in memory.
- **Inventory per physical copy** (`book_copies`). A loan is bound to one copy, so stock is the
  count of copies with status `available`. Lost or damaged copies are tracked individually.
- **Concurrency**: loan approval locks the chosen copy row (`SELECT ... FOR UPDATE`) inside a
  transaction; a partial unique index blocks two open loans on the same copy.
- **Status machine**: loan transitions are declared in one enum (`LoanStatus::canTransitionTo`);
  services reject anything else.
- **Notifications**: Laravel database notifications (in-app), plus mail when `MAIL_*` is set.
- **Covers** stored on the configured filesystem disk; Open Library cover URLs for imported books.
- **Digital reading** only for books whose chapters were uploaded by an admin (rights holder or
  public domain). No scraping.

## Deployment target

- Backend: Render web service (Docker), free plan.
- Database: Supabase PostgreSQL (session pooler, `sslmode=require`).
- Scheduler: `php artisan schedule:run` triggered daily by a GitHub Actions cron calling a
  protected endpoint (Render free has no cron).
- Flutter: API base URL from `--dart-define=API_BASE_URL=...`; no hard-coded localhost.
