<?php

namespace App\Http\Controllers\Web;

use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Http\Resources\LoanResource;
use App\Http\Resources\ReviewResource;
use App\Models\Book;
use App\Models\Category;
use App\Models\Favorite;
use App\Models\Loan;
use App\Services\CatalogQuery;
use App\Services\LoanService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class CatalogController extends Controller
{
    public function __construct(private CatalogQuery $catalog) {}

    public function index(Request $request): Response
    {
        $filters = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'category' => ['nullable', 'string', 'max:80'],
            'available' => ['nullable', 'boolean'],
            'sort' => ['nullable', Rule::in(CatalogQuery::SORTS)],
            'view' => ['nullable', Rule::in(['grid', 'list'])],
        ]);

        return Inertia::render('public/catalog', [
            'books' => BookResource::collection($this->catalog->paginate($filters, $request->user(), 24)),
            'categories' => Category::query()->withCount('books')->orderBy('name')->get(['id', 'name', 'slug'])
                ->map(fn ($c) => ['name' => $c->name, 'slug' => $c->slug, 'books_count' => $c->books_count]),
            'filters' => [
                'q' => $filters['q'] ?? '',
                'category' => $filters['category'] ?? '',
                'available' => (bool) ($filters['available'] ?? false),
                'sort' => $filters['sort'] ?? 'newest',
                'view' => $filters['view'] ?? 'grid',
            ],
        ]);
    }

    public function show(Request $request, string $slug): Response
    {
        $viewer = $request->user();
        $book = $this->catalog->base($viewer)->where('slug', $slug)->firstOrFail();
        $categoryIds = $book->categories->pluck('id');

        $related = $this->catalog->base($viewer)
            ->whereKeyNot($book->id)
            ->whereHas('categories', fn ($c) => $c->whereIn('categories.id', $categoryIds))
            ->orderByDesc('loans_count')
            ->limit(8)
            ->get();

        $activeLoan = $viewer
            ? Loan::query()->active()->where('user_id', $viewer->id)->where('book_id', $book->id)->with('copy')->first()
            : null;

        $request->attributes->set('seo_book', $book);

        return Inertia::render('public/book', [
            'book' => (new BookResource($book))->resolve($request),
            'reviews' => ReviewResource::collection($book->visibleReviews()->with('user:id,name')->latest()->limit(20)->get()),
            'myReview' => $viewer ? $book->reviews()->where('user_id', $viewer->id)->first()?->only('id', 'rating', 'body') : null,
            'related' => BookResource::collection($related),
            'activeLoan' => $activeLoan ? (new LoanResource($activeLoan))->resolve($request) : null,
            'canReview' => $viewer !== null,
            'rules' => HomeController::rules(),
        ]);
    }

    public function borrow(Request $request, Book $book, LoanService $loans): RedirectResponse
    {
        $data = $request->validate(['note' => ['nullable', 'string', 'max:500']]);
        $loans->request($request->user(), $book, $data['note'] ?? null);

        return back()->with('success', 'Permintaan pinjam terkirim. Kami kabari setelah buku disiapkan.');
    }

    public function toggleFavorite(Request $request, Book $book): RedirectResponse
    {
        $favorite = Favorite::where('user_id', $request->user()->id)->where('book_id', $book->id)->first();
        if ($favorite) {
            $favorite->delete();

            return back()->with('success', 'Dihapus dari favorit.');
        }
        Favorite::create(['user_id' => $request->user()->id, 'book_id' => $book->id]);

        return back()->with('success', 'Disimpan ke favorit.');
    }
}
