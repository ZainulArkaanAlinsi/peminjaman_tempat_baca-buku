<?php

namespace App\Http\Controllers\Admin;

use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\LoanResource;
use App\Models\AuditLog;
use App\Models\Loan;
use App\Services\LibraryStats;
use Inertia\Inertia;
use Inertia\Response;

class DashboardController extends Controller
{
    public function __invoke(LibraryStats $stats): Response
    {
        return Inertia::render('admin/dashboard', [
            'overview' => $stats->overview(),
            'monthly' => $stats->monthly(6),
            'popular' => $stats->popularBooks(5),
            'returns' => $stats->returnPerformance(),
            'queue' => LoanResource::collection(
                Loan::query()->status(LoanStatus::Pending, LoanStatus::ReturnRequested, LoanStatus::Overdue)
                    ->with(['book.authors', 'user', 'copy'])->oldest('requested_at')->limit(8)->get()
            ),
            'activity' => AuditLog::query()->with('actor:id,name')->latest('created_at')->limit(10)->get()
                ->map(fn ($l) => AuditController::present($l)),
        ]);
    }
}
