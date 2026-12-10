# Database design

PostgreSQL. All tables have `id` (bigint) and `created_at`/`updated_at` unless noted.

| Table | Purpose | Key columns and constraints |
|---|---|---|
| `users` | Members and staff | `email` unique; `role` (`member`, `admin`); `status` (`active`, `suspended`); `password` hashed |
| `authors` | Book authors | `name`; `slug` unique |
| `publishers` | Publishers | `name`; `slug` unique |
| `categories` | Genres | `name`; `slug` unique |
| `books` | Titles | `slug` unique; `isbn` unique nullable; `publisher_id` FK nullable (null on delete); `published_year`; `pages`; `language`; `description`; `cover_path`/`cover_url`; `is_featured`; soft deletes |
| `author_book` | Many-to-many | PK (`author_id`, `book_id`); cascade on delete |
| `book_category` | Many-to-many | PK (`book_id`, `category_id`); cascade on delete |
| `book_copies` | Physical copies | `book_id` FK cascade; `code` unique (e.g. `BSP-000123-02`); `status` (`available`, `on_loan`, `maintenance`, `lost`); index (`book_id`, `status`) |
| `loans` | Borrowing transactions | `user_id` FK; `book_id` FK; `book_copy_id` FK nullable; `status`; `requested_at`, `approved_at`, `borrowed_at`, `due_at`, `return_requested_at`, `returned_at`, `cancelled_at`; `rejection_reason`; `processed_by` FK users nullable; index (`user_id`, `status`), (`status`, `due_at`) |
| `favorites` | Saved books | unique (`user_id`, `book_id`) |
| `reviews` | Ratings | unique (`user_id`, `book_id`); `rating` 1..5 (check); `body`; `is_hidden` |
| `chapters` | Digital content (licensed only) | `book_id` FK cascade; `position`; unique (`book_id`, `position`); `title`; `body` |
| `reading_progress` | Per user per book | unique (`user_id`, `book_id`); `chapter_position`; `percent` |
| `bookmarks` | Saved places | `user_id`, `book_id`, `chapter_position`, `note` |
| `library_settings` | Configurable rules | `key` unique; `value` |
| `audit_logs` | Admin actions | `actor_id` FK nullable; `action`; `subject_type`/`subject_id`; `meta` json; `ip` |
| `notifications` | Laravel database notifications | standard schema |
| `personal_access_tokens` | Sanctum | standard schema |

## Loan statuses

`pending` → `approved` → `borrowed` → `return_requested` → `returned`, plus `rejected`,
`cancelled` and `overdue` (a borrowed loan past `due_at`). Allowed transitions:

| From | To |
|---|---|
| pending | approved, rejected, cancelled |
| approved | borrowed, cancelled |
| borrowed | return_requested, returned, overdue |
| overdue | return_requested, returned |
| return_requested | returned |

A copy is `on_loan` from `approved` until `returned`. Stock shown to users = copies with
status `available`.

## Settings (defaults)

| Key | Default | Meaning |
|---|---|---|
| `max_active_loans` | 3 | Open loans (pending, approved, borrowed, overdue, return_requested) per member |
| `loan_days` | 14 | Due date = pickup date + N days |
| `pickup_days` | 3 | Approved loans not picked up within N days can be cancelled by admin |
