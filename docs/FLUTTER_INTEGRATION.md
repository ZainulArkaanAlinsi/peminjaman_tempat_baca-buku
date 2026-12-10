# Flutter app x Laravel API integration

The Flutter app ("Buku Siap Pinjam") talks to the REST API in `backend/`
(`/api/v1`). Auth is Sanctum bearer tokens. The old fake login and the Open
Library / dummy book data are gone.

## Configuring the API URL

The base URL is a compile-time constant (`lib/config/app_config.dart`):

```
--dart-define=API_BASE_URL=https://your-host/api/v1
```

Default (Android emulator + `php artisan serve`): `http://10.0.2.2:8000/api/v1`.
No production URL is hardcoded; pass it at build time.

| Target | Value |
|---|---|
| Android emulator | `http://10.0.2.2:8000/api/v1` (default) |
| iOS simulator / desktop / web on same machine | `http://localhost:8000/api/v1` |
| Real device on LAN | `http://<LAN-IP>:8000/api/v1` (run `php artisan serve --host=0.0.0.0`) |
| Production | `https://<domain>/api/v1` |

```
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
flutter build apk --release --dart-define=API_BASE_URL=https://example.com/api/v1
flutter build web --dart-define=API_BASE_URL=https://example.com/api/v1
```

Cleartext HTTP is allowed only in the Android **debug** manifest
(`android/app/src/debug/AndroidManifest.xml`). Release builds must use HTTPS.
For the web build the API must send CORS headers for the app origin.

## Architecture

```
lib/config/app_config.dart       API_BASE_URL
lib/services/api_client.dart     http client: JSON headers, bearer, 15s timeout, ApiException
lib/services/token_store.dart    flutter_secure_storage (token only)
lib/services/*_service.dart      auth, book (catalogue/favorites/reviews), loan, notification, reading
lib/models/                      Book, Loan(+LoanStatus), Review, AppNotification, Category, Chapter, User, Paged
lib/controllers/                 GetX: auth, book, loans, favorites, notifications, shell, book_detail
lib/pages/                       main_shell (4 tabs), home, catalog, loans, account, detail, reader, ...
```

Dependencies are registered in `lib/app/bindings.dart`. Controllers accept an
optional service in their constructor so tests inject fakes.

### Errors

`ApiException { status, message, fieldErrors, reason }`:

- `status == 0`: network/timeout -> "Tidak ada koneksi. Periksa internet lalu coba lagi."
- 401 with a stored token: token cleared, app returns to login with a toast.
- 422 validation: first field error is shown; 422 loan rule: `message` shown as is (`reason` kept).
- 403 (suspended account) shows the server message; 429 and 5xx get friendly messages.

### Screens and endpoints

| Screen | Endpoints |
|---|---|
| Splash | `GET /auth/me` (token check; offline -> retry button) |
| Login / Register | `POST /auth/login`, `POST /auth/register` |
| Beranda | `GET /books/featured`, `/books/popular`, `/categories` |
| Katalog | `GET /books?q&category&available&sort&page` (infinite scroll) |
| Detail | `GET /books/{slug}`, `/books/{slug}/reviews`, `GET /loans?scope=active`, `POST /loans`, `POST /favorites`, `DELETE /favorites/{slug}`, `POST /books/{slug}/reviews`, `PUT /reviews/{id}` |
| Pinjaman | `GET /loans?scope=active\|history`, `POST /loans/{id}/cancel`, `POST /loans/{id}/return` |
| Favorit | `GET /favorites` |
| Notifikasi | `GET /notifications` (`meta.unread`), `POST /notifications/{id}/read`, `POST /notifications/read-all` |
| Reader | `GET /books/{slug}/chapters`, `/chapters/{n}`, `GET/PUT /books/{slug}/progress` |
| Akun | `GET /auth/me`, `PUT /auth/profile`, `POST /auth/logout` |

### Sync with the website / admin

`MainShell` refreshes the visible tab when you switch to it and when the app
returns to the foreground (`WidgetsBindingObserver`). Pull-to-refresh is on
every list.

## Checks

```
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

## Known gaps in the API

- `GET /books/{book}/reviews` is outside `auth:sanctum` and `ReviewController::index`
  uses `$request->user()` (default guard), so `is_mine` is always false. The app
  falls back to matching the author name. Fix: use `$request->user('sanctum')`.
- No endpoint exposes library settings (`max_active_loans`, `loan_days`,
  `pickup_days`), so the loan confirmation text is generic.
- Book `description` is only returned by `GET /books/{slug}`; lists send `excerpt`.
