<?php

use App\Http\Controllers\Admin;
use App\Http\Controllers\Web\AccountController;
use App\Http\Controllers\Web\CatalogController;
use App\Http\Controllers\Web\HomeController;
use App\Http\Controllers\Web\PageController;
use App\Http\Controllers\Web\ReaderController;
use App\Http\Controllers\Web\ReviewController;
use Illuminate\Support\Facades\Route;

// Public, indexable
Route::get('/', HomeController::class)->name('home');
Route::get('katalog', [CatalogController::class, 'index'])->name('catalog');
Route::get('buku/{slug}', [CatalogController::class, 'show'])->name('books.show');
Route::get('halaman/{page}', [PageController::class, 'show'])->name('page');
Route::get('sitemap.xml', [PageController::class, 'sitemap'])->name('sitemap');
Route::get('robots.txt', [PageController::class, 'robots'])->name('robots');
Route::view('offline', 'offline')->name('offline');

Route::middleware(['auth', 'active'])->group(function () {
    Route::post('buku/{book}/pinjam', [CatalogController::class, 'borrow'])->middleware('throttle:loans')->name('books.borrow');
    Route::post('buku/{book}/favorit', [CatalogController::class, 'toggleFavorite'])->name('books.favorite');
    Route::post('buku/{book}/ulasan', [ReviewController::class, 'store'])->name('reviews.store');
    Route::delete('ulasan/{review}', [ReviewController::class, 'destroy'])->name('reviews.destroy');
    Route::get('baca/{book}/{position?}', [ReaderController::class, 'show'])->whereNumber('position')->name('reader.show');

    Route::prefix('akun')->group(function () {
        Route::get('/', [AccountController::class, 'overview'])->name('dashboard');
        Route::get('peminjaman', [AccountController::class, 'loans'])->name('account.loans');
        Route::post('peminjaman/{loan}/batal', [AccountController::class, 'cancelLoan'])->name('account.loans.cancel');
        Route::post('peminjaman/{loan}/kembalikan', [AccountController::class, 'returnLoan'])->name('account.loans.return');
        Route::get('favorit', [AccountController::class, 'favorites'])->name('account.favorites');
        Route::get('ulasan', [AccountController::class, 'reviews'])->name('account.reviews');
        Route::get('notifikasi', [AccountController::class, 'notifications'])->name('account.notifications');
        Route::post('notifikasi/baca-semua', [AccountController::class, 'readAllNotifications'])->name('account.notifications.readAll');
        Route::post('notifikasi/{id}/baca', [AccountController::class, 'readNotification'])->name('account.notifications.read');
    });

    Route::prefix('admin')->name('admin.')->middleware('admin')->group(function () {
        Route::get('/', Admin\DashboardController::class)->name('dashboard');

        Route::get('peminjaman', [Admin\LoanController::class, 'index'])->name('loans.index');
        Route::get('peminjaman/ekspor', [Admin\LoanController::class, 'export'])->name('loans.export');
        Route::post('peminjaman/{loan}/setujui', [Admin\LoanController::class, 'approve'])->name('loans.approve');
        Route::post('peminjaman/{loan}/tolak', [Admin\LoanController::class, 'reject'])->name('loans.reject');
        Route::post('peminjaman/{loan}/serahkan', [Admin\LoanController::class, 'handOver'])->name('loans.handOver');
        Route::post('peminjaman/{loan}/terima-kembali', [Admin\LoanController::class, 'confirmReturn'])->name('loans.confirmReturn');
        Route::post('peminjaman/{loan}/batal', [Admin\LoanController::class, 'cancel'])->name('loans.cancel');

        Route::get('buku', [Admin\BookController::class, 'index'])->name('books.index');
        Route::get('buku/baru', [Admin\BookController::class, 'create'])->name('books.create');
        Route::post('buku', [Admin\BookController::class, 'store'])->name('books.store');
        Route::get('buku/ekspor', [Admin\BookController::class, 'export'])->name('books.export');
        Route::post('buku/impor', [Admin\BookController::class, 'import'])->name('books.import');
        Route::get('buku/{book}', [Admin\BookController::class, 'edit'])->withTrashed()->name('books.edit');
        Route::post('buku/{book}', [Admin\BookController::class, 'update'])->name('books.update'); // POST for multipart cover upload
        Route::delete('buku/{book}', [Admin\BookController::class, 'destroy'])->name('books.destroy');
        Route::post('buku/{id}/pulihkan', [Admin\BookController::class, 'restore'])->whereNumber('id')->name('books.restore');
        Route::post('buku/{book}/eksemplar', [Admin\BookController::class, 'addCopies'])->name('books.copies.store');
        Route::patch('eksemplar/{copy}', [Admin\BookController::class, 'updateCopy'])->name('copies.update');
        Route::delete('eksemplar/{copy}', [Admin\BookController::class, 'destroyCopy'])->name('copies.destroy');

        Route::get('data/{type}', [Admin\TaxonomyController::class, 'index'])->name('taxonomy.index');
        Route::post('data/{type}', [Admin\TaxonomyController::class, 'store'])->name('taxonomy.store');
        Route::put('data/{type}/{id}', [Admin\TaxonomyController::class, 'update'])->whereNumber('id')->name('taxonomy.update');
        Route::delete('data/{type}/{id}', [Admin\TaxonomyController::class, 'destroy'])->whereNumber('id')->name('taxonomy.destroy');

        Route::get('anggota', [Admin\MemberController::class, 'index'])->name('members.index');
        Route::get('anggota/{user}', [Admin\MemberController::class, 'show'])->name('members.show');
        Route::patch('anggota/{user}', [Admin\MemberController::class, 'update'])->name('members.update');

        Route::get('ulasan', [Admin\ReviewController::class, 'index'])->name('reviews.index');
        Route::post('ulasan/{review}/toggle', [Admin\ReviewController::class, 'toggle'])->name('reviews.toggle');
        Route::delete('ulasan/{review}', [Admin\ReviewController::class, 'destroy'])->name('reviews.destroy');

        Route::get('laporan', Admin\ReportController::class)->name('reports');
        Route::get('log', Admin\AuditController::class)->name('audit');
        Route::get('pengaturan', [Admin\SettingsController::class, 'edit'])->name('settings.edit');
        Route::put('pengaturan', [Admin\SettingsController::class, 'update'])->name('settings.update');
    });
});

// Scheduler trigger for hosts without cron (called by a GitHub Actions schedule).
Route::post('internal/cron', function (\Illuminate\Http\Request $request) {
    $token = (string) config('library.cron_token');
    abort_unless($token !== '' && hash_equals($token, (string) $request->bearerToken()), 403);
    \Illuminate\Support\Facades\Artisan::call('loans:maintain');

    return response()->json(['ok' => true, 'output' => trim(\Illuminate\Support\Facades\Artisan::output())]);
})->middleware('throttle:10,1')->withoutMiddleware([\Illuminate\Foundation\Http\Middleware\ValidateCsrfToken::class])->name('internal.cron');

require __DIR__.'/settings.php';
require __DIR__.'/auth.php';
