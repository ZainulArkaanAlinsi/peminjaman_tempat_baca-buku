# Admin guide

Open `/admin` with an admin account. On Render, list the email in `LIBRARY_ADMIN_EMAILS`; a
registered account with that email becomes admin on the next boot. Alternatively run
`php artisan library:admin email` from a shell.

## Daily loan desk (Peminjaman)
1. **Menunggu persetujuan** — check the member, then **Setujui** (a copy is reserved and the member
   is told to pick it up) or **Tolak** with a reason the member will read.
2. **Siap diambil** — when the member arrives, **Serahkan buku**. The loan period starts now; due
   date = today + loan days.
3. **Dipinjam / Terlambat / Menunggu pengembalian** — when the book comes back, **Terima kembali**
   and choose its condition: good (back in stock), needs repair (maintenance), or lost.
4. Approved loans not picked up within the pickup window are cancelled automatically every hour.
Export the current list with **Ekspor CSV**.

## Books and stock (Buku & stok)
- **Tambah buku**: title, authors, publisher, ISBN, categories, cover (JPG/PNG/WebP ≤ 2 MB), and
  initial number of copies. Each copy gets a code like `BSP-000123-01` — write it inside the book.
- On a book page, manage copies: shelf, notes, status (available, maintenance, lost). Copies on
  loan cannot be edited or deleted. Copies with history are marked lost instead of deleted.
- **Arsipkan** hides a book from the catalogue (refused while a copy is on loan). **Pulihkan**
  brings it back.
- **Impor CSV** columns: `title, authors, isbn, publisher, published_year, pages, categories,
  copies, description` (separate several authors/categories with `;`). Rows with an existing ISBN
  are skipped.

## Members, reviews, settings
- **Anggota**: search, open a member to see history, suspend (logs them out of the app immediately)
  or change role.
- **Ulasan**: hide inappropriate reviews (reversible) or delete.
- **Pengaturan**: max active loans, loan days, pickup days, reminder days. Changes apply to new
  loans.
- **Laporan** and **Log aktivitas** show real data only; every admin action is logged. "Anggota
  baru" counts member accounts only, not admins.
