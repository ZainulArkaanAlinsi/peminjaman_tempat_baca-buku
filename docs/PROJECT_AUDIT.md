# Project audit: Buku Siap Pinjam

Audit date: 2026-12-10. Scope: the Flutter app at the repository root (`lib/`, `test/`,
`pubspec.yaml`, platform folders) at commit `33d93a8` (iOS restyle branch).

## 1. What exists

| Area | Finding | Evidence |
|---|---|---|
| Platforms | Flutter project with android, ios, web, windows, linux and macos folders. | repo root |
| State management | GetX controllers (`AuthController`, `BookController`, `UserController`). | `lib/controllers/` |
| Routing | GetX named routes: splash, login, register, home, book detail, reader, profile. | `lib/app/routes.dart` |
| Theme | iOS-style theme with light and dark tokens (restyled in `33d93a8`). | `lib/app/theme.dart` |
| Book data | Loaded from the public Open Library API, with a generated local dummy list as fallback. | `lib/services/openlibrary_service.dart`, `BookController.generateDummyBooks` |
| Reading | Reader shows generated sample "chapters" (Open Library has no full text). | `OpenLibraryService`, `ReaderPage` |
| Tests | 6 tests: filter logic, JSON round-trip, detail page, reader navigation. All pass. | `test/widget_test.dart` |
| Web deploy | GitHub Pages workflow builds `flutter build web` on every push to `main`. | `.github/workflows/deploy-web.yml` |

## 2. Critical findings

1. **Authentication is simulated.** `AuthService.login` accepts any email and password of 6+
   characters after a fake delay, then stores the user in SharedPreferences. There is no server,
   no password check and no token. Any user can "log in" as anyone.
2. **No backend.** `ApiService.baseUrl` is the placeholder `https://api.example.com`.
   `API_INTEGRATION.md` lists endpoints that do not exist anywhere.
3. **No borrowing.** The app is called "Buku Siap Pinjam" but has no borrow, return, due date,
   stock or approval logic.
4. **Placeholder data shown as real.** Ratings and reader counts are generated client-side,
   not stored anywhere. Chapter text is a hard-coded sample.
5. **Favorites and reading history are device-only** (SharedPreferences). They do not sync
   between devices or platforms.

## 3. Other findings

- Unused code: `GoogleBooksService`, `MockBookService`, `ApiService`, `UserController`,
  `lib/utils/helpers.dart`. `AppConstants.googleBooksKey` is a placeholder string.
- `QUICK_START.md` is empty (0 bytes).
- `flutter_html` is pinned to an old `html` package via `dependency_overrides` (documented in
  `pubspec.yaml`).
- Icon tree shaking fails for web builds (`IconTreeShakerException`); CI uses
  `--no-tree-shake-icons`.
- Release Android build is signed with the debug key (`android/app/build.gradle.kts`).
- No secrets found in tracked files (searched for key, secret, token and password assignments).

## 4. What is kept

- The Flutter app, its GetX structure, routes, iOS theme and tests.
- Open Library stays only as an import source for seeding the real catalogue
  (titles, authors, covers, ISBNs). It is no longer the runtime data source.

## 5. What changes (see `IMPLEMENTATION_PLAN.md`)

- New Laravel backend in `backend/` with PostgreSQL, Sanctum tokens and `/api/v1`.
- Real accounts, borrowing workflow, stock per physical copy, favorites, reviews,
  notifications, reading progress and bookmarks, all stored server-side.
- New public website and admin dashboard (React, TypeScript, Inertia) served by the same backend.
- Flutter switches from simulated auth and Open Library to the API.
