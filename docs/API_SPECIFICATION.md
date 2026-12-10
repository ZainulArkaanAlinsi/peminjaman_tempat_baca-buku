# API specification (`/api/v1`)

Base URL: `https://<host>/api/v1`. JSON only (`Accept: application/json`).
Auth: Sanctum personal access token, `Authorization: Bearer <token>`.
Source of truth: `backend/routes/api.php`, controllers in `backend/app/Http/Controllers/Api/V1`,
response shapes in `backend/app/Http/Resources`.

## Conventions

| Case | Status | Body |
|---|---|---|
| Single resource | 200/201 | `{"data": {...}}` |
| List | 200 | `{"data": [...], "links": {...}, "meta": {"current_page", "last_page", "total", ...}}` |
| Validation error | 422 | `{"message", "errors": {"field": ["..."]}}` |
| Loan rule broken | 422 | `{"message", "reason"}` — reason: `duplicate`, `limit_reached`, `out_of_stock`, `account_suspended`, `book_unavailable`, `invalid_transition` |
| Not signed in / token revoked | 401 | `{"message"}` |
| Suspended account or not admin | 403 | `{"message"}` |
| Rate limited | 429 | auth 10/min per IP, API 120/min per user, loan requests 10/min |

Books are addressed by `slug` in URLs; loan creation takes `book_id`.

## Public

| Method | Path | Notes |
|---|---|---|
| GET | `/health` | liveness |
| POST | `/auth/register` | `name, email, password, password_confirmation, device_name?` → 201 `{token, user}` |
| POST | `/auth/login` | `email, password, device_name?` → `{token, user}` |
| POST | `/auth/forgot-password` | `email`; same answer whether the email exists or not |
| GET | `/books` | `q` (title, author, ISBN, publisher), `category` (slug), `available` (bool), `sort` (`newest`, `popular`, `rating`, `title`), `per_page` ≤ 60 |
| GET | `/books/featured`, `/books/popular` | 12 items |
| GET | `/books/{slug}` | includes `description`, stock, rating, `is_favorite` when a token is sent |
| GET | `/books/{slug}/related` | same category |
| GET | `/books/{slug}/reviews` | visible reviews, `is_mine` when a token is sent |
| GET | `/categories` | with `books_count` |
| GET | `/settings/library` | `loan_days`, `max_active_loans`, `pickup_days` |

## Member (token required)

| Method | Path | Notes |
|---|---|---|
| GET | `/auth/me` · POST `/auth/logout` | logout revokes the current token |
| PUT | `/auth/profile` | `name, email, phone?` |
| PUT | `/auth/password` | `current_password, password, password_confirmation` |
| GET | `/loans?scope=active\|history\|all` | |
| POST | `/loans` | `book_id, note?` → 201 pending loan |
| GET | `/loans/{id}` | own loans only (404 otherwise) |
| POST | `/loans/{id}/cancel` | pending or approved |
| POST | `/loans/{id}/return` | borrowed or overdue → return_requested |
| GET/POST | `/favorites` | POST `book_id`, idempotent |
| DELETE | `/favorites/{slug}` | |
| POST | `/books/{slug}/reviews` | `rating` 1–5, `body?`; one per member per book |
| PUT/DELETE | `/reviews/{id}` | own review |
| GET | `/notifications` | `meta.unread` |
| POST | `/notifications/{id}/read`, `/notifications/read-all` | |
| GET | `/reading/history` | |
| GET | `/books/{slug}/chapters`, `/books/{slug}/chapters/{n}` | only books with uploaded/public-domain text |
| GET/PUT | `/books/{slug}/progress` | `chapter_position, percent` |
| GET/POST | `/books/{slug}/bookmarks` · DELETE `/bookmarks/{id}` | |

## Admin (token of an admin account)

| Method | Path |
|---|---|
| GET | `/admin/stats` (overview, monthly, popular, categories, returns) |
| GET | `/admin/loans?status=&q=` |
| POST | `/admin/loans/{id}/approve` · `/reject` (`reason`) · `/hand-over` · `/confirm-return` (`condition`: available, maintenance, lost) · `/cancel` |

Book, category, member, review and settings management is done in the web admin
(`/admin/*`), which calls the same services.

## Loan statuses

`pending → approved → borrowed → return_requested → returned`; `borrowed → overdue` (scheduler);
`pending → rejected`; `pending|approved → cancelled`. Any other transition returns 422
`invalid_transition`. See `DATABASE_DESIGN.md`.
