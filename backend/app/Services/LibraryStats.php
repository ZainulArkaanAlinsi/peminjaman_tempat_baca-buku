<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Enums\UserRole;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Loan;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/** Every number here is computed from database records. */
class LibraryStats
{
    public function overview(): array
    {
        $copies = BookCopy::query()->select('status', DB::raw('count(*) as total'))->groupBy('status')->pluck('total', 'status');
        $loans = Loan::query()->select('status', DB::raw('count(*) as total'))->groupBy('status')->pluck('total', 'status');

        return [
            'books' => Book::count(),
            'copies' => (int) $copies->sum(),
            'copies_available' => (int) ($copies[CopyStatus::Available->value] ?? 0),
            'copies_on_loan' => (int) ($copies[CopyStatus::OnLoan->value] ?? 0),
            'copies_maintenance' => (int) ($copies[CopyStatus::Maintenance->value] ?? 0),
            'copies_lost' => (int) ($copies[CopyStatus::Lost->value] ?? 0),
            'members' => User::where('role', UserRole::Member->value)->count(),
            'pending' => (int) ($loans[LoanStatus::Pending->value] ?? 0),
            'ready' => (int) ($loans[LoanStatus::Approved->value] ?? 0),
            'borrowed' => (int) (($loans[LoanStatus::Borrowed->value] ?? 0) + ($loans[LoanStatus::ReturnRequested->value] ?? 0)),
            'overdue' => (int) ($loans[LoanStatus::Overdue->value] ?? 0),
            'returned' => (int) ($loans[LoanStatus::Returned->value] ?? 0),
            'return_requested' => (int) ($loans[LoanStatus::ReturnRequested->value] ?? 0),
        ];
    }

    /** Loans requested and returned per month for the last N months, oldest first. */
    public function monthly(int $months = 6): array
    {
        $start = now()->startOfMonth()->subMonths($months - 1);
        $requested = Loan::where('requested_at', '>=', $start)->get(['requested_at'])
            ->countBy(fn ($l) => $l->requested_at->format('Y-m'));
        $returned = Loan::where('returned_at', '>=', $start)->get(['returned_at'])
            ->countBy(fn ($l) => $l->returned_at->format('Y-m'));

        return collect(range(0, $months - 1))->map(function ($i) use ($start, $requested, $returned) {
            $month = $start->copy()->addMonths($i);
            $key = $month->format('Y-m');

            return [
                'month' => $key,
                'label' => $month->locale('id')->translatedFormat('M'),
                'requested' => (int) ($requested[$key] ?? 0),
                'returned' => (int) ($returned[$key] ?? 0),
            ];
        })->all();
    }

    public function popularBooks(int $limit = 5): array
    {
        return Book::query()
            ->withCount(['loans as loans_count' => fn ($q) => $q->whereNotIn('status', ['rejected', 'cancelled'])])
            ->whereHas('loans', fn ($q) => $q->whereNotIn('status', ['rejected', 'cancelled']))
            ->orderByDesc('loans_count')
            ->limit($limit)
            ->get(['id', 'title', 'slug'])
            ->map(fn ($b) => ['title' => $b->title, 'slug' => $b->slug, 'loans' => $b->loans_count])
            ->all();
    }

    public function categoryDistribution(): array
    {
        return DB::table('categories')
            ->leftJoin('book_category', 'categories.id', '=', 'book_category.category_id')
            ->leftJoin('book_copies', 'book_copies.book_id', '=', 'book_category.book_id')
            ->groupBy('categories.id', 'categories.name')
            ->orderByDesc(DB::raw('count(book_copies.id)'))
            ->get(['categories.name', DB::raw('count(book_copies.id) as copies')])
            ->map(fn ($r) => ['name' => $r->name, 'copies' => (int) $r->copies])
            ->all();
    }

    /** Share of returned loans that came back on or before the due date, last 90 days. */
    public function returnPerformance(): array
    {
        $returned = Loan::status(LoanStatus::Returned)
            ->where('returned_at', '>=', Carbon::now()->subDays(90))
            ->whereNotNull('due_at')
            ->get(['returned_at', 'due_at']);
        $onTime = $returned->filter(fn ($l) => $l->returned_at->lte($l->due_at))->count();

        return [
            'returned' => $returned->count(),
            'on_time' => $onTime,
            'late' => $returned->count() - $onTime,
            'on_time_rate' => $returned->count() ? round($onTime / $returned->count() * 100) : null,
        ];
    }
}
