<?php

use App\Http\Controllers\Api\V1\Admin\LoanAdminController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BookController;
use App\Http\Controllers\Api\V1\FavoriteController;
use App\Http\Controllers\Api\V1\LoanController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\ReadingController;
use App\Http\Controllers\Api\V1\ReviewController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->name('api.v1.')->group(function () {
    Route::get('health', fn () => ['status' => 'ok', 'time' => now()->toIso8601String()])->name('health');

    // Auth (rate limited against credential stuffing)
    Route::middleware('throttle:auth')->group(function () {
        Route::post('auth/register', [AuthController::class, 'register'])->name('auth.register');
        Route::post('auth/login', [AuthController::class, 'login'])->name('auth.login');
        Route::post('auth/forgot-password', [AuthController::class, 'forgotPassword'])->name('auth.forgot');
    });

    // Public catalogue
    Route::middleware('throttle:api')->group(function () {
        Route::get('books', [BookController::class, 'index'])->name('books.index');
        Route::get('books/featured', [BookController::class, 'featured'])->name('books.featured');
        Route::get('books/popular', [BookController::class, 'popular'])->name('books.popular');
        Route::get('books/{slug}', [BookController::class, 'show'])->name('books.show');
        Route::get('books/{book}/related', [BookController::class, 'related'])->name('books.related');
        Route::get('books/{book}/reviews', [ReviewController::class, 'index'])->name('books.reviews');
        Route::get('categories', [BookController::class, 'categories'])->name('categories.index');
        Route::get('settings/library', fn () => ['data' => \App\Http\Controllers\Web\HomeController::rules()])->name('settings.library');
    });

    Route::middleware(['auth:sanctum', 'active', 'throttle:api'])->group(function () {
        Route::post('auth/logout', [AuthController::class, 'logout'])->name('auth.logout');
        Route::get('auth/me', [AuthController::class, 'me'])->name('auth.me');
        Route::put('auth/profile', [AuthController::class, 'updateProfile'])->name('auth.profile');
        Route::put('auth/password', [AuthController::class, 'updatePassword'])->name('auth.password');

        Route::get('loans', [LoanController::class, 'index'])->name('loans.index');
        Route::post('loans', [LoanController::class, 'store'])->middleware('throttle:loans')->name('loans.store');
        Route::get('loans/{loan}', [LoanController::class, 'show'])->name('loans.show');
        Route::post('loans/{loan}/cancel', [LoanController::class, 'cancel'])->name('loans.cancel');
        Route::post('loans/{loan}/return', [LoanController::class, 'requestReturn'])->name('loans.return');

        Route::get('favorites', [FavoriteController::class, 'index'])->name('favorites.index');
        Route::post('favorites', [FavoriteController::class, 'store'])->name('favorites.store');
        Route::delete('favorites/{book}', [FavoriteController::class, 'destroy'])->name('favorites.destroy');

        Route::post('books/{book}/reviews', [ReviewController::class, 'store'])->name('reviews.store');
        Route::put('reviews/{review}', [ReviewController::class, 'update'])->name('reviews.update');
        Route::delete('reviews/{review}', [ReviewController::class, 'destroy'])->name('reviews.destroy');

        Route::get('notifications', [NotificationController::class, 'index'])->name('notifications.index');
        Route::post('notifications/read-all', [NotificationController::class, 'markAllRead'])->name('notifications.readAll');
        Route::post('notifications/{id}/read', [NotificationController::class, 'markRead'])->name('notifications.read');

        Route::get('reading/history', [ReadingController::class, 'history'])->name('reading.history');
        Route::get('books/{book}/chapters', [ReadingController::class, 'chapters'])->name('reading.chapters');
        Route::get('books/{book}/chapters/{position}', [ReadingController::class, 'chapter'])->whereNumber('position')->name('reading.chapter');
        Route::get('books/{book}/progress', [ReadingController::class, 'progress'])->name('reading.progress');
        Route::put('books/{book}/progress', [ReadingController::class, 'saveProgress'])->name('reading.saveProgress');
        Route::get('books/{book}/bookmarks', [ReadingController::class, 'bookmarks'])->name('reading.bookmarks');
        Route::post('books/{book}/bookmarks', [ReadingController::class, 'addBookmark'])->name('reading.addBookmark');
        Route::delete('bookmarks/{bookmark}', [ReadingController::class, 'deleteBookmark'])->name('reading.deleteBookmark');

        Route::prefix('admin')->name('admin.')->middleware('admin')->group(function () {
            Route::get('stats', [LoanAdminController::class, 'stats'])->name('stats');
            Route::get('loans', [LoanAdminController::class, 'index'])->name('loans.index');
            Route::post('loans/{loan}/approve', [LoanAdminController::class, 'approve'])->name('loans.approve');
            Route::post('loans/{loan}/reject', [LoanAdminController::class, 'reject'])->name('loans.reject');
            Route::post('loans/{loan}/hand-over', [LoanAdminController::class, 'handOver'])->name('loans.handOver');
            Route::post('loans/{loan}/confirm-return', [LoanAdminController::class, 'confirmReturn'])->name('loans.confirmReturn');
            Route::post('loans/{loan}/cancel', [LoanAdminController::class, 'cancel'])->name('loans.cancel');
        });
    });
});
