<?php

use App\Models\Book;
use App\Models\Category;
use App\Models\Loan;
use App\Models\User;
use Illuminate\Support\Facades\Notification;
use Inertia\Testing\AssertableInertia as Assert;

beforeEach(fn () => Notification::fake());

it('renders the home page with real stats', function () {
    Book::factory()->count(3)->withAuthor()->withCopies(2)->create();

    $this->get('/')->assertOk()->assertInertia(fn (Assert $page) => $page
        ->component('public/home')
        ->where('stats.books', 3)
        ->where('stats.copies_available', 6)
        ->has('latest.data', 3));
});

it('passes real member context to the home page only for signed-in members', function () {
    $book = Book::factory()->withCopies(1)->create();
    $member = User::factory()->create();

    $this->get('/')->assertInertia(fn (Assert $page) => $page->where('member', null));

    $this->actingAs($member)->get('/')->assertOk()->assertInertia(fn (Assert $page) => $page
        ->where('member.active_loans', 0)
        ->where('member.overdue', 0)
        ->where('member.next_due_at', null)
        ->where('member.reading', null));
});

it('filters the catalogue and shows a book page', function () {
    $cat = Category::factory()->create(['slug' => 'sejarah', 'name' => 'Sejarah']);
    $book = Book::factory()->withAuthor('Ahmad Tohari')->withCopies(1)->inCategory($cat)->create(['title' => 'Ronggeng Dukuh Paruk']);
    Book::factory()->create();

    $this->get('/katalog?category=sejarah')->assertOk()->assertInertia(fn (Assert $page) => $page
        ->component('public/catalog')->has('books.data', 1)->where('filters.category', 'sejarah'));

    $this->get("/buku/{$book->slug}")->assertOk()->assertInertia(fn (Assert $page) => $page
        ->component('public/book')
        ->where('book.title', 'Ronggeng Dukuh Paruk')
        ->where('book.copies_available', 1)
        ->where('activeLoan', null));
});

it('lets a member borrow from the website and see it in the account', function () {
    $book = Book::factory()->withCopies(1)->create();
    $member = User::factory()->create();

    $this->actingAs($member)->post("/buku/{$book->slug}/pinjam")->assertRedirect()->assertSessionHas('success');
    $this->actingAs($member)->get('/akun/peminjaman')->assertOk()->assertInertia(fn (Assert $page) => $page
        ->component('account/loans')->has('loans.data', 1)->where('loans.data.0.status', 'pending'));

    // Second request for the same title shows the rule as an error flash, not a crash.
    $this->actingAs($member)->from("/buku/{$book->slug}")->post("/buku/{$book->slug}/pinjam")->assertRedirect("/buku/{$book->slug}")->assertSessionHas('error');
});

it('syncs a loan made through the API with the website account', function () {
    $book = Book::factory()->withCopies(1)->create();
    $member = User::factory()->create();
    $token = $member->createToken('android')->plainTextToken;

    $this->withToken($token)->postJson('/api/v1/loans', ['book_id' => $book->id])->assertCreated();
    app('auth')->forgetGuards();

    $this->actingAs($member)->get('/akun')->assertInertia(fn (Assert $page) => $page
        ->component('account/overview')->where('counts.active', 1));
});

it('blocks guests and members from admin pages', function () {
    $this->get('/admin')->assertRedirect('/login');
    $this->actingAs(User::factory()->create())->get('/admin')->assertForbidden();
    $this->actingAs(User::factory()->admin()->create())->get('/admin')->assertOk()
        ->assertInertia(fn (Assert $page) => $page->component('admin/dashboard')->has('overview'));
});

it('counts only members as new members in the report', function () {
    $admin = User::factory()->admin()->create();
    User::factory()->count(2)->create();

    $this->actingAs($admin)->get('/admin/laporan')->assertOk()
        ->assertInertia(fn (Assert $page) => $page->component('admin/reports')->where('newMembers', 2));
});

it('renders the error page for unknown admin records', function () {
    $this->actingAs(User::factory()->admin()->create())->get('/admin/buku/tidak-ada')->assertNotFound()
        ->assertInertia(fn (Assert $page) => $page->component('error')->where('status', 404));
});

it('lets an admin run the loan desk from the dashboard', function () {
    $book = Book::factory()->withCopies(1)->create();
    $admin = User::factory()->admin()->create();
    $loan = app(App\Services\LoanService::class)->request(User::factory()->create(), $book);

    $this->actingAs($admin)->post("/admin/peminjaman/{$loan->id}/setujui")->assertSessionHas('success');
    $this->actingAs($admin)->post("/admin/peminjaman/{$loan->id}/serahkan")->assertSessionHas('success');
    $this->actingAs($admin)->post("/admin/peminjaman/{$loan->id}/terima-kembali", ['condition' => 'available'])->assertSessionHas('success');

    expect($loan->fresh()->status->value)->toBe('returned');
    $this->actingAs($admin)->get('/admin/log')->assertInertia(fn (Assert $page) => $page->has('logs.data', 3));
});

it('creates and edits a book with copies as admin', function () {
    $admin = User::factory()->admin()->create();
    $cat = Category::factory()->create();

    $this->actingAs($admin)->post('/admin/buku', [
        'title' => 'Laskar Pelangi', 'authors' => ['Andrea Hirata'], 'publisher' => 'Bentang Pustaka',
        'isbn' => '978-979-3062-79-2', 'language' => 'id', 'categories' => [$cat->id], 'initial_copies' => 3,
    ])->assertRedirect();

    $book = Book::where('title', 'Laskar Pelangi')->firstOrFail();
    expect($book->copies()->count())->toBe(3)
        ->and($book->isbn)->toBe('9789793062792')
        ->and($book->authors()->first()->name)->toBe('Andrea Hirata');

    $this->actingAs($admin)->post("/admin/buku/{$book->slug}", [
        'title' => 'Laskar Pelangi (Edisi Baru)', 'authors' => ['Andrea Hirata'], 'language' => 'id', 'categories' => [],
    ])->assertSessionHas('success');
    expect($book->fresh()->title)->toBe('Laskar Pelangi (Edisi Baru)');
});

it('refuses to archive a book that is on loan', function () {
    $book = Book::factory()->withCopies(1)->create();
    $admin = User::factory()->admin()->create();
    $svc = app(App\Services\LoanService::class);
    $svc->approve($svc->request(User::factory()->create(), $book), $admin);

    $this->actingAs($admin)->delete("/admin/buku/{$book->slug}")->assertSessionHas('error');
    expect($book->fresh()->trashed())->toBeFalse();
});

it('updates loan rules from settings and applies them', function () {
    $admin = User::factory()->admin()->create();
    $this->actingAs($admin)->put('/admin/pengaturan', ['max_active_loans' => 1, 'loan_days' => 7, 'pickup_days' => 2, 'reminder_days_before' => 1])
        ->assertSessionHas('success');

    $member = User::factory()->create();
    [$a, $b] = Book::factory()->count(2)->withCopies(1)->create();
    $this->actingAs($member)->post("/buku/{$a->slug}/pinjam")->assertSessionHas('success');
    $this->actingAs($member)->post("/buku/{$b->slug}/pinjam")->assertSessionHas('error');
});

it('serves sitemap and robots', function () {
    $book = Book::factory()->create();
    $this->get('/sitemap.xml')->assertOk()->assertSee("/buku/{$book->slug}", false);
    $this->get('/robots.txt')->assertOk()->assertSee('Disallow: /admin');
});

it('marks personalised pages as private so they are not cached', function () {
    $this->actingAs(User::factory()->create())->get('/akun')->assertHeader('Cache-Control', 'no-store, private');
});

it('protects the cron endpoint with a token', function () {
    config(['library.cron_token' => 'secret-token']);
    $this->post('/internal/cron')->assertForbidden();
    $this->withToken('secret-token')->post('/internal/cron')->assertOk()->assertJson(['ok' => true]);
});

it('promotes configured admin emails on bootstrap', function () {
    $user = User::factory()->unverified()->create(['email' => 'pustakawan@example.com']);
    config(['library.admin_emails' => ['pustakawan@example.com']]);

    $this->artisan('library:bootstrap', ['--min' => 0])->assertSuccessful();

    expect($user->fresh()->role->value)->toBe('admin')
        ->and($user->fresh()->email_verified_at)->not->toBeNull();
});
