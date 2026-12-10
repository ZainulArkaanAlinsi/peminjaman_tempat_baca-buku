<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\LoanResource;
use App\Models\Loan;
use App\Services\LibraryStats;
use App\Services\LoanService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

class LoanAdminController extends Controller
{
    public function __construct(private LoanService $loans) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        $data = $request->validate([
            'status' => ['nullable', Rule::enum(LoanStatus::class)],
            'q' => ['nullable', 'string', 'max:100'],
        ]);

        $query = Loan::query()->with(['book.authors', 'user', 'copy'])->latest('requested_at');
        if (! empty($data['status'])) {
            $query->where('status', $data['status']);
        }
        if (! empty($data['q'])) {
            $like = '%'.mb_strtolower($data['q']).'%';
            $query->where(fn ($q) => $q
                ->whereHas('user', fn ($u) => $u->whereRaw('lower(name) like ?', [$like])->orWhereRaw('lower(email) like ?', [$like]))
                ->orWhereHas('book', fn ($b) => $b->whereRaw('lower(title) like ?', [$like])));
        }

        return LoanResource::collection($query->paginate(30));
    }

    public function approve(Request $request, Loan $loan): LoanResource
    {
        return $this->present($this->loans->approve($loan, $request->user()));
    }

    public function reject(Request $request, Loan $loan): LoanResource
    {
        $data = $request->validate(['reason' => ['required', 'string', 'max:500']]);

        return $this->present($this->loans->reject($loan, $request->user(), $data['reason']));
    }

    public function handOver(Request $request, Loan $loan): LoanResource
    {
        return $this->present($this->loans->handOver($loan, $request->user()));
    }

    public function confirmReturn(Request $request, Loan $loan): LoanResource
    {
        $data = $request->validate([
            'condition' => ['nullable', Rule::in([CopyStatus::Available->value, CopyStatus::Maintenance->value, CopyStatus::Lost->value])],
        ]);
        $condition = CopyStatus::from($data['condition'] ?? CopyStatus::Available->value);

        return $this->present($this->loans->confirmReturn($loan, $request->user(), $condition));
    }

    public function cancel(Request $request, Loan $loan): LoanResource
    {
        return $this->present($this->loans->cancel($loan, $request->user()));
    }

    public function stats(LibraryStats $stats): JsonResponse
    {
        return response()->json(['data' => [
            'overview' => $stats->overview(),
            'monthly' => $stats->monthly(),
            'popular' => $stats->popularBooks(),
            'categories' => $stats->categoryDistribution(),
            'returns' => $stats->returnPerformance(),
        ]]);
    }

    private function present(Loan $loan): LoanResource
    {
        return new LoanResource($loan->load(['book.authors', 'user', 'copy']));
    }
}
