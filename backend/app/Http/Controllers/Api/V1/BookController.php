<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Models\Category;
use App\Services\CatalogQuery;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

class BookController extends Controller
{
    public function __construct(private CatalogQuery $catalog) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        $filters = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'category' => ['nullable', 'string', 'max:80'],
            'available' => ['nullable', 'boolean'],
            'sort' => ['nullable', Rule::in(CatalogQuery::SORTS)],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:60'],
        ]);

        return BookResource::collection(
            $this->catalog->paginate($filters, $request->user('sanctum'), (int) ($filters['per_page'] ?? 20))
        );
    }

    public function featured(Request $request): AnonymousResourceCollection
    {
        return BookResource::collection(
            $this->catalog->base($request->user('sanctum'))->where('is_featured', true)->latest('id')->limit(12)->get()
        );
    }

    public function popular(Request $request): AnonymousResourceCollection
    {
        return BookResource::collection(
            $this->catalog->base($request->user('sanctum'))->orderByDesc('loans_count')->orderBy('title')->limit(12)->get()
        );
    }

    public function show(Request $request, string $slug): BookResource
    {
        $book = $this->catalog->base($request->user('sanctum'))->where('slug', $slug)->firstOrFail();

        return new BookResource($book);
    }

    public function related(Request $request, Book $book): AnonymousResourceCollection
    {
        $categoryIds = $book->categories()->pluck('categories.id');

        return BookResource::collection(
            $this->catalog->base($request->user('sanctum'))
                ->whereKeyNot($book->id)
                ->whereHas('categories', fn ($c) => $c->whereIn('categories.id', $categoryIds))
                ->orderByDesc('loans_count')
                ->limit(8)
                ->get()
        );
    }

    public function categories()
    {
        return [
            'data' => Category::query()
                ->withCount('books')
                ->orderBy('name')
                ->get(['id', 'name', 'slug'])
                ->map(fn ($c) => ['name' => $c->name, 'slug' => $c->slug, 'books_count' => $c->books_count]),
        ];
    }
}
