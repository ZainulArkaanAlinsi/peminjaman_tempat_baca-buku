<?php

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Exceptions\LoanException;
use App\Models\Book;
use App\Models\LibrarySetting;
use App\Models\Loan;
use App\Models\User;
use App\Notifications\LoanUpdated;
use App\Services\LoanService;
use Illuminate\Support\Facades\Notification;

beforeEach(function () {
    Notification::fake();
    $this->service = app(LoanService::class);
    $this->admin = User::factory()->admin()->create();
    $this->member = User::factory()->create();
});

it('runs the full loan lifecycle and keeps stock correct', function () {
    $book = Book::factory()->withCopies(1)->create();

    $loan = $this->service->request($this->member, $book);
    expect($loan->status)->toBe(LoanStatus::Pending);
    expect($book->copies()->where('status', 'available')->count())->toBe(1);

    $loan = $this->service->approve($loan, $this->admin);
    expect($loan->status)->toBe(LoanStatus::Approved)
        ->and($loan->copy->status)->toBe(CopyStatus::OnLoan);

    $loan = $this->service->handOver($loan, $this->admin);
    expect($loan->status)->toBe(LoanStatus::Borrowed)
        ->and($loan->due_at->isSameDay(now()->addDays(14)))->toBeTrue();

    $loan = $this->service->requestReturn($loan, $this->member);
    expect($loan->status)->toBe(LoanStatus::ReturnRequested);

    $loan = $this->service->confirmReturn($loan, $this->admin);
    expect($loan->status)->toBe(LoanStatus::Returned)
        ->and($loan->copy->fresh()->status)->toBe(CopyStatus::Available);

    Notification::assertSentTo($this->member, LoanUpdated::class, fn ($n) => $n->event === 'returned');
    Notification::assertSentToTimes($this->member, LoanUpdated::class, 4); // requested, approved, borrowed, returned
});

it('rejects a request when no copy is available', function () {
    $book = Book::factory()->withCopies(1, CopyStatus::OnLoan)->create();

    $this->service->request($this->member, $book);
})->throws(LoanException::class, 'Semua eksemplar sedang dipinjam');

it('blocks a second active loan of the same title', function () {
    $book = Book::factory()->withCopies(2)->create();
    $this->service->request($this->member, $book);

    $this->service->request($this->member, $book);
})->throws(LoanException::class, 'sudah punya peminjaman aktif');

it('enforces the configurable active-loan limit', function () {
    LibrarySetting::put('max_active_loans', 2);
    $books = Book::factory()->count(3)->withCopies(1)->create();

    $this->service->request($this->member, $books[0]);
    $this->service->request($this->member, $books[1]);

    $this->service->request($this->member, $books[2]);
})->throws(LoanException::class, 'Batas 2 peminjaman aktif');

it('refuses suspended members', function () {
    $book = Book::factory()->withCopies(1)->create();

    $this->service->request(User::factory()->suspended()->create(), $book);
})->throws(LoanException::class, 'dinonaktifkan');

it('does not approve more loans than copies', function () {
    $book = Book::factory()->withCopies(1)->create();
    $first = $this->service->request($this->member, $book);
    $second = $this->service->request(User::factory()->create(), $book);

    $this->service->approve($first, $this->admin);

    expect(fn () => $this->service->approve($second, $this->admin))
        ->toThrow(LoanException::class, 'Tidak ada eksemplar tersedia');
    expect($book->copies()->where('status', 'on_loan')->count())->toBe(1);
});

it('rejects invalid status transitions', function () {
    $book = Book::factory()->withCopies(1)->create();
    $loan = $this->service->request($this->member, $book);

    expect(fn () => $this->service->handOver($loan, $this->admin))->toThrow(LoanException::class, 'tidak bisa diubah');
    expect(fn () => $this->service->confirmReturn($loan, $this->admin))->toThrow(LoanException::class);

    $loan = $this->service->reject($loan, $this->admin, 'Buku sedang direstorasi');
    expect(fn () => $this->service->approve($loan, $this->admin))->toThrow(LoanException::class);
});

it('releases the copy when an approved loan is cancelled', function () {
    $book = Book::factory()->withCopies(1)->create();
    $loan = $this->service->approve($this->service->request($this->member, $book), $this->admin);

    $this->service->cancel($loan, $this->member);

    expect($book->copies()->first()->status)->toBe(CopyStatus::Available);
});

it('does not let a member act on another member\'s loan', function () {
    $book = Book::factory()->withCopies(1)->create();
    $loan = $this->service->request($this->member, $book);

    $this->service->cancel($loan, User::factory()->create());
})->throws(Symfony\Component\HttpKernel\Exception\HttpException::class);

it('marks overdue loans and sends reminders once', function () {
    $book = Book::factory()->withCopies(2)->create();
    $late = $this->service->handOver($this->service->approve($this->service->request($this->member, $book), $this->admin), $this->admin);
    $late->update(['due_at' => now()->subDay()]);

    $other = User::factory()->create();
    $soon = $this->service->handOver($this->service->approve($this->service->request($other, $book), $this->admin), $this->admin);
    $soon->update(['due_at' => now()->addDay()]);

    expect($this->service->markOverdue())->toBe(1)
        ->and($late->fresh()->status)->toBe(LoanStatus::Overdue)
        ->and($this->service->sendDueReminders())->toBe(1)
        ->and($this->service->sendDueReminders())->toBe(0);

    // An overdue loan can still be returned.
    expect($this->service->confirmReturn($late->fresh(), $this->admin)->status)->toBe(LoanStatus::Returned);
});

it('expires approvals that were not picked up', function () {
    $book = Book::factory()->withCopies(1)->create();
    $loan = $this->service->approve($this->service->request($this->member, $book), $this->admin);
    Loan::whereKey($loan->id)->update(['approved_at' => now()->subDays(5)]);

    expect($this->service->expireUnclaimed())->toBe(1)
        ->and($loan->fresh()->status)->toBe(LoanStatus::Cancelled)
        ->and($book->copies()->first()->status)->toBe(CopyStatus::Available);
});

it('allows only the transitions declared in the state machine', function () {
    expect(LoanStatus::Returned->allowedNext())->toBe([])
        ->and(LoanStatus::Pending->canTransitionTo(LoanStatus::Borrowed))->toBeFalse()
        ->and(LoanStatus::Borrowed->canTransitionTo(LoanStatus::Overdue))->toBeTrue();
});
