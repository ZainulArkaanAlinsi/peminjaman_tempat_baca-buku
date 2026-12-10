<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Exceptions\LoanException;
use App\Models\AuditLog;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\LibrarySetting;
use App\Models\Loan;
use App\Models\User;
use App\Notifications\LoanUpdated;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * The only place where loan status and copy status change.
 * Web controllers, API controllers and scheduled commands all call this class.
 */
class LoanService
{
    public function request(User $member, Book $book, ?string $note = null): Loan
    {
        if (! $member->isActive()) {
            throw new LoanException('Akun kamu sedang dinonaktifkan. Hubungi petugas perpustakaan.', 'account_suspended');
        }
        if ($book->trashed()) {
            throw new LoanException('Buku ini sudah tidak tersedia di katalog.', 'book_unavailable');
        }

        try {
            $loan = DB::transaction(function () use ($member, $book, $note) {
                // Serialize requests per member so the limit check cannot be raced.
                User::query()->whereKey($member->id)->lockForUpdate()->first();

                if (Loan::query()->active()->where('user_id', $member->id)->where('book_id', $book->id)->exists()) {
                    throw new LoanException('Kamu sudah punya peminjaman aktif untuk buku ini.', 'duplicate');
                }

                $limit = LibrarySetting::int('max_active_loans');
                if (Loan::query()->active()->where('user_id', $member->id)->count() >= $limit) {
                    throw new LoanException("Batas {$limit} peminjaman aktif tercapai. Kembalikan buku dulu sebelum meminjam lagi.", 'limit_reached');
                }

                if (! $book->copies()->where('status', CopyStatus::Available->value)->exists()) {
                    throw new LoanException('Semua eksemplar sedang dipinjam. Coba lagi nanti.', 'out_of_stock');
                }

                return Loan::create([
                    'user_id' => $member->id,
                    'book_id' => $book->id,
                    'status' => LoanStatus::Pending,
                    'requested_at' => now(),
                    'member_note' => $note,
                ]);
            });
        } catch (UniqueConstraintViolationException) {
            throw new LoanException('Kamu sudah punya peminjaman aktif untuk buku ini.', 'duplicate');
        }

        $this->notify($loan, 'requested');

        return $loan;
    }

    public function approve(Loan $loan, User $admin): Loan
    {
        $loan = DB::transaction(function () use ($loan, $admin) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::Approved);

            $copy = BookCopy::query()
                ->where('book_id', $loan->book_id)
                ->where('status', CopyStatus::Available->value)
                ->orderBy('id')
                ->lockForUpdate()
                ->first();

            if (! $copy) {
                throw new LoanException('Tidak ada eksemplar tersedia untuk disiapkan.', 'out_of_stock');
            }

            $copy->update(['status' => CopyStatus::OnLoan]);
            $loan->update([
                'status' => LoanStatus::Approved,
                'book_copy_id' => $copy->id,
                'approved_at' => now(),
                'processed_by' => $admin->id,
            ]);
            AuditLog::record('loan.approved', $loan, ['copy' => $copy->code]);

            return $loan;
        });

        $this->notify($loan, 'approved');

        return $loan;
    }

    public function reject(Loan $loan, User $admin, string $reason): Loan
    {
        $loan = DB::transaction(function () use ($loan, $admin, $reason) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::Rejected);
            $loan->update([
                'status' => LoanStatus::Rejected,
                'rejection_reason' => $reason,
                'processed_by' => $admin->id,
            ]);
            AuditLog::record('loan.rejected', $loan, ['reason' => $reason]);

            return $loan;
        });

        $this->notify($loan, 'rejected');

        return $loan;
    }

    /** Member picks the book up at the desk. The loan period starts now. */
    public function handOver(Loan $loan, User $admin): Loan
    {
        $loan = DB::transaction(function () use ($loan, $admin) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::Borrowed);
            $loan->update([
                'status' => LoanStatus::Borrowed,
                'borrowed_at' => now(),
                'due_at' => now()->addDays(LibrarySetting::int('loan_days'))->endOfDay(),
                'processed_by' => $admin->id,
            ]);
            AuditLog::record('loan.borrowed', $loan);

            return $loan;
        });

        $this->notify($loan, 'borrowed');

        return $loan;
    }

    public function requestReturn(Loan $loan, User $member): Loan
    {
        $this->assertOwner($loan, $member);

        return DB::transaction(function () use ($loan) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::ReturnRequested);
            $loan->update([
                'status' => LoanStatus::ReturnRequested,
                'return_requested_at' => now(),
            ]);

            return $loan;
        });
    }

    public function confirmReturn(Loan $loan, User $admin, CopyStatus $copyCondition = CopyStatus::Available): Loan
    {
        $loan = DB::transaction(function () use ($loan, $admin, $copyCondition) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::Returned);
            $loan->update([
                'status' => LoanStatus::Returned,
                'returned_at' => now(),
                'processed_by' => $admin->id,
            ]);
            $this->releaseCopy($loan, $copyCondition);
            AuditLog::record('loan.returned', $loan, ['copy_condition' => $copyCondition->value]);

            return $loan;
        });

        $this->notify($loan, 'returned');

        return $loan;
    }

    /** Member cancels their own pending or approved request; admin may cancel any. */
    public function cancel(Loan $loan, User $actor): Loan
    {
        if (! $actor->isAdmin()) {
            $this->assertOwner($loan, $actor);
        }

        $loan = DB::transaction(function () use ($loan, $actor) {
            $loan = $this->lock($loan);
            $this->assertTransition($loan, LoanStatus::Cancelled);
            $loan->update([
                'status' => LoanStatus::Cancelled,
                'cancelled_at' => now(),
                'processed_by' => $actor->isAdmin() ? $actor->id : $loan->processed_by,
            ]);
            $this->releaseCopy($loan, CopyStatus::Available);
            if ($actor->isAdmin()) {
                AuditLog::record('loan.cancelled', $loan);
            }

            return $loan;
        });

        if ($actor->isAdmin()) {
            $this->notify($loan, 'cancelled');
        }

        return $loan;
    }

    /** Scheduled: borrowed loans past their due date become overdue. Returns the count. */
    public function markOverdue(): int
    {
        $count = 0;
        Loan::query()
            ->status(LoanStatus::Borrowed)
            ->where('due_at', '<', now())
            ->with('book', 'user')
            ->chunkById(100, function ($loans) use (&$count) {
                foreach ($loans as $loan) {
                    $loan->update(['status' => LoanStatus::Overdue]);
                    $this->notify($loan, 'overdue');
                    $count++;
                }
            });

        return $count;
    }

    /** Scheduled: one reminder per loan a few days before the due date. */
    public function sendDueReminders(): int
    {
        $count = 0;
        Loan::query()
            ->status(LoanStatus::Borrowed)
            ->whereNull('reminded_at')
            ->whereBetween('due_at', [now(), now()->addDays(LibrarySetting::int('reminder_days_before'))->endOfDay()])
            ->with('book', 'user')
            ->chunkById(100, function ($loans) use (&$count) {
                foreach ($loans as $loan) {
                    $loan->update(['reminded_at' => now()]);
                    $this->notify($loan, 'due_soon');
                    $count++;
                }
            });

        return $count;
    }

    /** Scheduled: approved loans not picked up in time are cancelled and the copy is released. */
    public function expireUnclaimed(): int
    {
        $count = 0;
        Loan::query()
            ->status(LoanStatus::Approved)
            ->where('approved_at', '<', now()->subDays(LibrarySetting::int('pickup_days')))
            ->with('book', 'user')
            ->chunkById(100, function ($loans) use (&$count) {
                foreach ($loans as $loan) {
                    DB::transaction(function () use ($loan) {
                        $loan->update(['status' => LoanStatus::Cancelled, 'cancelled_at' => now()]);
                        $this->releaseCopy($loan, CopyStatus::Available);
                    });
                    $this->notify($loan, 'cancelled');
                    $count++;
                }
            });

        return $count;
    }

    private function lock(Loan $loan): Loan
    {
        return Loan::query()->whereKey($loan->id)->lockForUpdate()->firstOrFail();
    }

    private function assertTransition(Loan $loan, LoanStatus $next): void
    {
        if (! $loan->status->canTransitionTo($next)) {
            throw new LoanException(
                "Peminjaman berstatus \"{$loan->status->label()}\" tidak bisa diubah menjadi \"{$next->label()}\".",
                'invalid_transition',
            );
        }
    }

    private function assertOwner(Loan $loan, User $member): void
    {
        if ($loan->user_id !== $member->id) {
            abort(403);
        }
    }

    private function releaseCopy(Loan $loan, CopyStatus $status): void
    {
        if ($loan->book_copy_id) {
            BookCopy::query()->whereKey($loan->book_copy_id)->update(['status' => $status->value]);
        }
    }

    private function notify(Loan $loan, string $event): void
    {
        $loan->loadMissing('book', 'user');
        $loan->user?->notify(new LoanUpdated($loan, $event));
    }
}
