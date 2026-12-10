<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Models\Book;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;

/** Catalogue listing shared by the website and the API, so filters behave the same everywhere. */
class CatalogQuery
{
    public const SORTS = ['newest', 'popular', 'rating', 'title'];

    /**
     * @param  array{q?: ?string, category?: ?string, available?: mixed, sort?: ?string}  $filters
     */
    public function paginate(array $filters, ?User $viewer, int $perPage = 24): LengthAwarePaginator
    {
        return $this->query($filters, $viewer)
            ->paginate(min(max($perPage, 1), 60))
            ->withQueryString();
    }

    public function query(array $filters, ?User $viewer): Builder
    {
        $query = $this->base($viewer)->search($filters['q'] ?? null);

        if (! empty($filters['category'])) {
            $query->whereHas('categories', fn ($c) => $c->where('slug', $filters['category']));
        }

        if (filter_var($filters['available'] ?? false, FILTER_VALIDATE_BOOLEAN)) {
            $query->whereHas('copies', fn ($c) => $c->where('status', CopyStatus::Available->value));
        }

        return match ($filters['sort'] ?? 'newest') {
            'popular' => $query->orderByDesc('loans_count')->orderBy('title'),
            'rating' => $query->orderByRaw('rating_avg is null')->orderByDesc('rating_avg')->orderBy('title'),
            'title' => $query->orderBy('title'),
            default => $query->latest('id'),
        };
    }

    /** Book query with authors, categories, stock, rating and the viewer's favorite flag. */
    public function base(?User $viewer): Builder
    {
        $query = Book::query()
            ->with(['authors:id,name,slug', 'categories:id,name,slug', 'publisher:id,name'])
            ->withStats()
            ->withCount('chapters');

        if ($viewer) {
            $query->withExists(['favorites as is_favorite' => fn ($f) => $f->where('user_id', $viewer->id)]);
        }

        return $query;
    }
}
