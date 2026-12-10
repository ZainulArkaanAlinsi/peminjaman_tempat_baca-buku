# Implementation plan

Each phase ends with its tests passing before the next phase starts.

| Phase | Deliverable | Verification |
|---|---|---|
| 1 Audit | `PROJECT_AUDIT.md`, `SYSTEM_ARCHITECTURE.md`, `DATABASE_DESIGN.md` | Reviewed against code |
| 2 Backend core | `backend/` Laravel 12 + React starter kit; migrations, models, enums, `LoanService`, settings, audit log, seeders (Open Library import) | Pest/PHPUnit feature tests for every loan transition, stock and concurrency rules |
| 3 REST API | `/api/v1` with Sanctum: auth, books, categories, loans, favorites, reviews, notifications, reading progress, bookmarks | API feature tests; `API_SPECIFICATION.md` |
| 4 Design system | iOS-style tokens (grouped background `#F2F2F7`, white cells, forest green tint `#2F5D46`), system font with Large Titles, glass bars, generated cloth covers (Fraunces only on covers); same look in Flutter | Light and dark screenshots |
| 5 Public website | Home, catalogue (search, filters, sort, grid/list, pagination), book detail with borrow action, account area (loans, favorites, reviews, notifications), static pages, error pages | Feature tests + browser check at 390 px and 1280 px |
| 6 Admin | Overview with real metrics and charts, books and copies, categories/authors/publishers, members, loan queue (approve, reject, hand over, confirm return), reviews moderation, settings, audit log, CSV export | Feature tests for authorization and actions |
| 7 Flutter | API client with token storage, real login/register, catalogue, detail, borrow, my loans, favorites, notifications, reading progress | `flutter analyze`, `flutter test`, run against local backend |
| 8 PWA | Manifest, icons, service worker (static assets + offline page only), install prompt, update notice | Lighthouse installability check in Chrome |
| 9 Integration | Same account across web and Flutter; admin change visible in both | Manual scenario run A–D, recorded in `FEATURE_MATRIX.md` |
| 10 QA and security | Full test run, `composer audit`, `npm audit`, authorization review | Reports in the final summary |
| 11 Deployment | Render Blueprint (web service + Render PostgreSQL), `DEPLOYMENT.md`, `PRODUCTION_CHECKLIST.md`, release APK on GitHub Releases | Live URL health check |

Out of scope unless asked: payments, real-time websockets (polling and refresh on focus are
enough at this scale), separate microservices.
