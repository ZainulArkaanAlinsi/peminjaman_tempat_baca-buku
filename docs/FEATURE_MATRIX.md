# Feature matrix

Status as of 2026-12-10. "Tested" means an automated test exercises it (backend Pest, Flutter test).
"Checked" means it was opened in a browser on the local server.

| Feature | Backend / API | Website | Admin | Flutter | Evidence |
|---|---|---|---|---|---|
| Register, login, logout | ✓ | ✓ | – | ✓ | Pest `ApiTest`, starter auth tests; Flutter `api_client_test` |
| Password reset | ✓ (mail) | ✓ | – | request link | Pest `PasswordResetTest` |
| Catalogue search/filter/sort/paginate | ✓ | ✓ | ✓ | ✓ | Pest `ApiTest`, `WebTest`; browser checked |
| Book detail with stock and rating | ✓ | ✓ | – | ✓ | Pest; browser checked |
| Borrow request with rules (limit, duplicate, stock) | ✓ | ✓ | – | ✓ | Pest `LoanServiceTest` (11 cases) |
| Approve / reject / hand over / confirm return / cancel | ✓ | – | ✓ | – | Pest `LoanServiceTest`, `WebTest` |
| No over-borrowing under concurrency | row locks + partial unique indexes | | | | Pest on SQLite and PostgreSQL 16 |
| Overdue detection, due reminders, expire unclaimed | ✓ (hourly `loans:maintain`) | | | | Pest |
| Favorites synced across platforms | ✓ | ✓ | – | ✓ | Pest |
| Reviews (one per member per book, moderation) | ✓ | ✓ | ✓ | ✓ | Pest |
| In-app notifications, read/unread | ✓ | ✓ | – | ✓ | Pest |
| Email notifications | ✓ when `LIBRARY_MAIL_NOTIFICATIONS=true` + `MAIL_*` | | | | not tested against a real mail server |
| Digital reading + progress + bookmarks | ✓ (public-domain texts) | ✓ | chapter count | ✓ | Pest; browser checked |
| Admin dashboard with real metrics and charts | ✓ | – | ✓ | – | Pest; browser checked |
| Books CRUD, cover upload, copies, CSV import/export, archive/restore | ✓ | – | ✓ | – | Pest `WebTest` (create/edit, archive guard) |
| Categories, authors, publishers CRUD | ✓ | – | ✓ | – | type-checked; not covered by Pest |
| Members: search, suspend, role | ✓ | – | ✓ | – | suspended token lockout in Pest |
| Reports, audit log, library settings | ✓ | – | ✓ | – | Pest (settings applied, audit entries) |
| SEO: titles, meta, canonical, OG, JSON-LD, sitemap, robots | ✓ | ✓ | noindex | – | Pest (sitemap/robots) |
| PWA: manifest, icons, service worker, offline page, update prompt | ✓ | ✓ | | – | install prompt seen in Chrome; Lighthouse not run |
| Private pages not cached | `Cache-Control: private, no-store` + SW skips private paths | | | | Pest |

## Cross-platform scenarios

| Scenario | Status |
|---|---|
| A. Borrow on Android → visible on website | Covered by Pest (`syncs a loan made through the API with the website account`); not run on a device |
| B. Admin changes stock → app and site | Same database and queries; Flutter refreshes on tab focus / app resume |
| C. Favorite on website → app | Same `favorites` table |
| D. Admin confirms return → all platforms | Same `loans` row; notification created |

## Not done / known gaps

- Flutter app not yet run against a live backend on a device.
- iOS build needs macOS + Xcode (not available here).
- Android Gradle needs Kotlin ≥ 2.2.20 for the current Flutter; debug APK built with `--android-skip-build-dependency-validation`.
- Lighthouse/performance scores not measured.
