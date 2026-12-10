<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\LoanResource;
use App\Models\Book;
use App\Models\Loan;
use App\Services\LoanService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

class LoanController extends Controller
{
    public function __construct(private LoanService $loans) {}

    /** scope: active (default), history, all */
    public function index(Request $request): AnonymousResourceCollection
    {
        $data = $request->validate([
            'scope' => ['nullable', Rule::in(['active', 'history', 'all'])],
        ]);

        $query = $request->user()->loans()->with(['book.authors', 'copy'])->latest('requested_at');

        match ($data['scope'] ?? 'active') {
            'active' => $query->active(),
            'history' => $query->status(LoanStatus::Returned, LoanStatus::Rejected, LoanStatus::Cancelled),
            default => null,
        };

        return LoanResource::collection($query->paginate(30));
    }

    public function store(Request $request): LoanResource
    {
        $data = $request->validate([
            'book_id' => ['required', 'integer'],
            'note' => ['nullable', 'string', 'max:500'],
        ]);

        $book = Book::findOrFail($data['book_id']);
        $loan = $this->loans->request($request->user(), $book, $data['note'] ?? null);

        return new LoanResource($loan->load(['book.authors', 'copy']));
    }

    public function show(Request $request, Loan $loan): LoanResource
    {
        abort_unless($loan->user_id === $request->user()->id, 404);

        return new LoanResource($loan->load(['book.authors', 'copy']));
    }

    public function cancel(Request $request, Loan $loan): LoanResource
    {
        abort_unless($loan->user_id === $request->user()->id, 404);

        return new LoanResource($this->loans->cancel($loan, $request->user())->load(['book.authors', 'copy']));
    }

    public function requestReturn(Request $request, Loan $loan): LoanResource
    {
        abort_unless($loan->user_id === $request->user()->id, 404);

        return new LoanResource($this->loans->requestReturn($loan, $request->user())->load(['book.authors', 'copy']));
    }
}
