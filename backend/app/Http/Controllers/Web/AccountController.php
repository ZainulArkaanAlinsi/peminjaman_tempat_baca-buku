<?php

namespace App\Http\Controllers\Web;

use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Http\Resources\LoanResource;
use App\Http\Resources\NotificationResource;
use App\Http\Resources\ReviewResource;
use App\Models\Loan;
use App\Models\ReadingProgress;
use App\Services\CatalogQuery;
use App\Services\LoanService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class AccountController extends Controller
{
    public function overview(Request $request): Response
    {
        $user = $request->user();
        $active = $user->loans()->active()->with(['book.authors', 'copy'])->orderBy('due_at')->latest('requested_at')->get();

        return Inertia::render('account/overview', [
            'activeLoans' => LoanResource::collection($active),
            'counts' => [
                'active' => $active->count(),
                'overdue' => $active->where('status', LoanStatus::Overdue)->count(),
                'returned' => $user->loans()->where('status', LoanStatus::Returned->value)->count(),
                'favorites' => $user->favorites()->count(),
                'reviews' => $user->reviews()->count(),
            ],
            'reading' => ReadingProgress::where('user_id', $user->id)->with('book:id,slug,title,cover_url,cover_path')->latest('updated_at')->limit(4)->get()
                ->map(fn ($p) => ['slug' => $p->book?->slug, 'title' => $p->book?->title, 'cover_url' => $p->book?->coverImageUrl(), 'percent' => $p->percent, 'chapter' => $p->chapter_position]),
            'notifications' => NotificationResource::collection($user->notifications()->limit(5)->get()),
            'rules' => HomeController::rules(),
        ]);
    }

    public function loans(Request $request): Response
    {
        $data = $request->validate(['scope' => ['nullable', Rule::in(['active', 'history', 'all'])]]);
        $scope = $data['scope'] ?? 'active';
        $query = $request->user()->loans()->with(['book.authors', 'copy'])->latest('requested_at');
        match ($scope) {
            'active' => $query->active(),
            'history' => $query->status(LoanStatus::Returned, LoanStatus::Rejected, LoanStatus::Cancelled),
            default => null,
        };

        return Inertia::render('account/loans', [
            'loans' => LoanResource::collection($query->paginate(20)->withQueryString()),
            'scope' => $scope,
            'rules' => HomeController::rules(),
        ]);
    }

    public function cancelLoan(Request $request, Loan $loan, LoanService $loans): RedirectResponse
    {
        abort_unless($loan->user_id === $request->user()->id, 404);
        $loans->cancel($loan, $request->user());

        return back()->with('success', 'Peminjaman dibatalkan.');
    }

    public function returnLoan(Request $request, Loan $loan, LoanService $loans): RedirectResponse
    {
        abort_unless($loan->user_id === $request->user()->id, 404);
        $loans->requestReturn($loan, $request->user());

        return back()->with('success', 'Pengembalian dicatat. Serahkan buku ke meja layanan untuk dikonfirmasi petugas.');
    }

    public function favorites(Request $request, CatalogQuery $catalog): Response
    {
        return Inertia::render('account/favorites', [
            'books' => BookResource::collection(
                $catalog->base($request->user())
                    ->whereHas('favorites', fn ($f) => $f->where('user_id', $request->user()->id))
                    ->orderBy('title')
                    ->paginate(24)
            ),
        ]);
    }

    public function reviews(Request $request): Response
    {
        return Inertia::render('account/reviews', [
            'reviews' => ReviewResource::collection(
                $request->user()->reviews()->with(['book.authors', 'user:id,name'])->latest()->paginate(20)
            ),
        ]);
    }

    public function notifications(Request $request): Response
    {
        return Inertia::render('account/notifications', [
            'notifications' => NotificationResource::collection($request->user()->notifications()->paginate(30)),
        ]);
    }

    public function readNotification(Request $request, string $id): RedirectResponse
    {
        $request->user()->notifications()->whereKey($id)->firstOrFail()->markAsRead();

        return back();
    }

    public function readAllNotifications(Request $request): RedirectResponse
    {
        $request->user()->unreadNotifications()->update(['read_at' => now()]);

        return back()->with('success', 'Semua notifikasi ditandai sudah dibaca.');
    }
}
