<?php

namespace App\Http\Controllers\Admin;

use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Models\Loan;
use App\Models\User;
use App\Services\LibraryStats;
use Inertia\Inertia;
use Inertia\Response;

class ReportController extends Controller
{
    public function __invoke(LibraryStats $stats): Response
    {
        return Inertia::render('admin/reports', [
            'overview' => $stats->overview(),
            'monthly' => $stats->monthly(12),
            'popular' => $stats->popularBooks(10),
            'categories' => $stats->categoryDistribution(),
            'returns' => $stats->returnPerformance(),
            'topMembers' => User::query()
                ->withCount(['loans as loans_count' => fn ($q) => $q->whereNotIn('status', ['rejected', 'cancelled'])])
                ->whereHas('loans')
                ->orderByDesc('loans_count')
                ->limit(10)
                ->get(['id', 'name'])
                ->map(fn ($u) => ['id' => $u->id, 'name' => $u->name, 'loans' => $u->loans_count]),
            'newMembers' => User::where('role', UserRole::Member->value)->where('created_at', '>=', now()->subDays(30))->count(),
            'requestsLast30' => Loan::where('requested_at', '>=', now()->subDays(30))->count(),
        ]);
    }
}
