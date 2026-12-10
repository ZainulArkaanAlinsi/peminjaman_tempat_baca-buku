<?php

use App\Models\Book;
use App\Models\Category;
use App\Models\Review;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('registers, logs in, reads the profile and logs out with a token', function () {
    $this->postJson('/api/v1/auth/register', [
        'name' => 'Rani', 'email' => 'rani@example.test',
        'password' => 'rahasia-123', 'password_confirmation' => 'rahasia-123',
    ])->assertCreated()->assertJsonPath('user.email', 'rani@example.test');

    $token = $this->postJson('/api/v1/auth/login', ['email' => 'rani@example.test', 'password' => 'rahasia-123'])
        ->assertOk()->json('token');

    $this->withToken($token)->getJson('/api/v1/auth/me')->assertOk()->assertJsonPath('data.name', 'Rani');
    $this->withToken($token)->postJson('/api/v1/auth/logout')->assertOk();

    app('auth')->forgetGuards();
    $this->withToken($token)->getJson('/api/v1/auth/me')->assertUnauthorized();
});

it('rejects wrong passwords without revealing which field was wrong', function () {
    User::factory()->create(['email' => 'a@example.test']);

    $this->postJson('/api/v1/auth/login', ['email' => 'a@example.test', 'password' => 'salah'])
        ->assertUnprocessable()->assertJsonPath('errors.email.0', 'Email atau kata sandi salah.');
});

it('lists, searches and filters the catalogue', function () {
    $fiksi = Category::factory()->create(['name' => 'Fiksi', 'slug' => 'fiksi']);
    Book::factory()->withAuthor('Pramoedya Ananta Toer')->withCopies(1)->inCategory($fiksi)->create(['title' => 'Bumi Manusia']);
    Book::factory()->withAuthor('Tere Liye')->withCopies(0)->create(['title' => 'Hujan']);

    $this->getJson('/api/v1/books')->assertOk()->assertJsonCount(2, 'data')->assertJsonStructure(['data', 'links', 'meta']);
    $this->getJson('/api/v1/books?q=pramoedya')->assertJsonCount(1, 'data')->assertJsonPath('data.0.title', 'Bumi Manusia');
    $this->getJson('/api/v1/books?category=fiksi')->assertJsonCount(1, 'data');
    $this->getJson('/api/v1/books?available=1')->assertJsonCount(1, 'data')->assertJsonPath('data.0.copies_available', 1);
    $this->getJson('/api/v1/books?sort=bogus')->assertUnprocessable();
});

it('shows a book with stock and rating', function () {
    $book = Book::factory()->withAuthor()->withCopies(3)->create();
    Review::factory()->create(['book_id' => $book->id, 'rating' => 4]);
    Review::factory()->create(['book_id' => $book->id, 'rating' => 5]);

    $this->getJson("/api/v1/books/{$book->slug}")
        ->assertOk()
        ->assertJsonPath('data.copies_total', 3)
        ->assertJsonPath('data.rating', 4.5)
        ->assertJsonPath('data.rating_count', 2)
        ->assertJsonPath('data.description', $book->description);
});

it('requires authentication for member endpoints', function () {
    $this->postJson('/api/v1/loans', ['book_id' => 1])->assertUnauthorized();
    $this->getJson('/api/v1/favorites')->assertUnauthorized();
});

it('borrows a book through the API and returns a clear error when out of stock', function () {
    $book = Book::factory()->withCopies(1)->create();
    Sanctum::actingAs($member = User::factory()->create());

    $this->postJson('/api/v1/loans', ['book_id' => $book->id])
        ->assertCreated()->assertJsonPath('data.status', 'pending')->assertJsonPath('data.can_cancel', true);
    $this->postJson('/api/v1/loans', ['book_id' => $book->id])
        ->assertUnprocessable()->assertJsonPath('reason', 'duplicate');
    $this->getJson('/api/v1/loans')->assertJsonCount(1, 'data');
});

it('lets members cancel only their own loans', function () {
    $book = Book::factory()->withCopies(1)->create();
    Sanctum::actingAs(User::factory()->create());
    $id = $this->postJson('/api/v1/loans', ['book_id' => $book->id])->json('data.id');

    Sanctum::actingAs(User::factory()->create());
    $this->postJson("/api/v1/loans/{$id}/cancel")->assertNotFound();
});

it('keeps admin endpoints away from members and lets admins process loans', function () {
    $book = Book::factory()->withCopies(1)->create();
    Sanctum::actingAs($member = User::factory()->create());
    $id = $this->postJson('/api/v1/loans', ['book_id' => $book->id])->json('data.id');
    $this->postJson("/api/v1/admin/loans/{$id}/approve")->assertForbidden();

    Sanctum::actingAs(User::factory()->admin()->create());
    $this->postJson("/api/v1/admin/loans/{$id}/approve")->assertOk()->assertJsonPath('data.status', 'approved');
    $this->postJson("/api/v1/admin/loans/{$id}/hand-over")->assertOk()->assertJsonPath('data.status', 'borrowed');
    $this->postJson("/api/v1/admin/loans/{$id}/confirm-return", ['condition' => 'available'])->assertOk()->assertJsonPath('data.status', 'returned');
    $this->getJson('/api/v1/admin/stats')->assertOk()->assertJsonPath('data.overview.returned', 1);
});

it('manages favorites and they show on the book', function () {
    $book = Book::factory()->create();
    Sanctum::actingAs(User::factory()->create());

    $this->postJson('/api/v1/favorites', ['book_id' => $book->id])->assertCreated();
    $this->postJson('/api/v1/favorites', ['book_id' => $book->id])->assertCreated(); // idempotent
    $this->getJson('/api/v1/favorites')->assertJsonCount(1, 'data');
    $this->getJson("/api/v1/books/{$book->slug}")->assertJsonPath('data.is_favorite', true);
    $this->deleteJson("/api/v1/favorites/{$book->slug}")->assertOk();
    $this->getJson('/api/v1/favorites')->assertJsonCount(0, 'data');
});

it('validates reviews and prevents duplicates', function () {
    $book = Book::factory()->create();
    Sanctum::actingAs($user = User::factory()->create());

    $this->postJson("/api/v1/books/{$book->slug}/reviews", ['rating' => 6])->assertUnprocessable();
    $id = $this->postJson("/api/v1/books/{$book->slug}/reviews", ['rating' => 5, 'body' => 'Bagus'])->assertCreated()->json('data.id');
    $this->postJson("/api/v1/books/{$book->slug}/reviews", ['rating' => 4])->assertUnprocessable();
    $this->putJson("/api/v1/reviews/{$id}", ['rating' => 3])->assertOk()->assertJsonPath('data.rating', 3);

    Sanctum::actingAs(User::factory()->create());
    $this->putJson("/api/v1/reviews/{$id}", ['rating' => 1])->assertForbidden();
});

it('records notifications and marks them read', function () {
    $book = Book::factory()->withCopies(1)->create();
    Sanctum::actingAs(User::factory()->create());
    $this->postJson('/api/v1/loans', ['book_id' => $book->id]);

    $this->getJson('/api/v1/notifications')->assertJsonPath('meta.unread', 1)->assertJsonPath('data.0.event', 'requested');
    $this->postJson('/api/v1/notifications/read-all')->assertOk();
    $this->getJson('/api/v1/notifications')->assertJsonPath('meta.unread', 0);
});

it('saves reading progress per member', function () {
    $book = Book::factory()->create();
    $book->chapters()->create(['position' => 1, 'title' => 'Bab 1', 'body' => '<p>Isi</p>']);
    Sanctum::actingAs(User::factory()->create());

    $this->getJson("/api/v1/books/{$book->slug}/chapters/1")->assertOk()->assertJsonPath('data.total', 1);
    $this->putJson("/api/v1/books/{$book->slug}/progress", ['chapter_position' => 1, 'percent' => 40])->assertOk();
    $this->getJson("/api/v1/books/{$book->slug}/progress")->assertJsonPath('data.percent', 40);
    $this->getJson('/api/v1/reading/history')->assertJsonPath('data.0.percent', 40);
});

it('locks out suspended accounts even with a valid token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('t')->plainTextToken;
    $user->update(['status' => 'suspended']);

    $this->withToken($token)->getJson('/api/v1/auth/me')->assertForbidden();
});

it('exposes the loan rules and marks the viewer\'s own review', function () {
    $this->getJson('/api/v1/settings/library')->assertOk()->assertJsonPath('data.loan_days', 14);

    $book = Book::factory()->create();
    $user = User::factory()->create();
    Review::factory()->create(['book_id' => $book->id, 'user_id' => $user->id]);
    $token = $user->createToken('t')->plainTextToken;
    $this->withToken($token)->getJson("/api/v1/books/{$book->slug}/reviews")->assertJsonPath('data.0.is_mine', true);
});
