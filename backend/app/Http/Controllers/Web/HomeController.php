<?php

namespace App\Http\Controllers\Web;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use App\Models\LibrarySetting;
use App\Models\Loan;
use App\Models\ReadingProgress;
use App\Models\User;
use App\Services\CatalogQuery;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class HomeController extends Controller
{
    public function __invoke(Request $request, CatalogQuery $catalog): Response
    {
        $viewer = $request->user();

        return Inertia::render('public/home', [
            'featured' => BookResource::collection($catalog->base($viewer)->where('is_featured', true)->latest('id')->limit(8)->get()),
            'popular' => BookResource::collection($catalog->base($viewer)->orderByDesc('loans_count')->orderBy('title')->limit(10)->get()),
            'latest' => BookResource::collection($catalog->base($viewer)->latest('id')->limit(10)->get()),
            'readable' => BookResource::collection($catalog->base($viewer)->has('chapters')->limit(6)->get()),
            'categories' => Category::query()->withCount('books')->orderByDesc('books_count')->get(['id', 'name', 'slug', 'description'])
                ->map(fn ($c) => ['name' => $c->name, 'slug' => $c->slug, 'description' => $c->description, 'books_count' => $c->books_count]),
            'stats' => [
                'books' => Book::count(),
                'copies_available' => BookCopy::where('status', CopyStatus::Available->value)->count(),
                'members' => User::where('role', UserRole::Member->value)->count(),
                'loans_completed' => Loan::where('status', LoanStatus::Returned->value)->count(),
            ],
            'rules' => self::rules(),
            'member' => $viewer ? self::memberContext($viewer) : null,
        ]);
    }

    /** Real, per-member context for the home hero (null parts are hidden by the client). */
    private static function memberContext(User $user): array
    {
        $active = $user->loans()->active()->get(['id', 'status', 'due_at']);
        $progress = ReadingProgress::where('user_id', $user->id)->with('book:id,slug,title,cover_url,cover_path')->latest('updated_at')->first();

        return [
            'active_loans' => $active->count(),
            'overdue' => $active->where('status', LoanStatus::Overdue)->count(),
            'next_due_at' => $active->whereNotNull('due_at')->sortBy('due_at')->first()?->due_at?->toIso8601String(),
            'reading' => $progress?->book ? ['slug' => $progress->book->slug, 'title' => $progress->book->title, 'cover_url' => $progress->book->coverImageUrl(), 'percent' => $progress->percent, 'chapter' => $progress->chapter_position] : null,
        ];
    }

    /** @return array{loan_days: int, max_active_loans: int, pickup_days: int} */
    public static function rules(): array
    {
        return [
            'loan_days' => LibrarySetting::int('loan_days'),
            'max_active_loans' => LibrarySetting::int('max_active_loans'),
            'pickup_days' => LibrarySetting::int('pickup_days'),
        ];
    }
}
