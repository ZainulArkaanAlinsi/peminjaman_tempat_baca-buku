<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Book */
class BookResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $available = $this->copies_available ?? null;

        return [
            'id' => $this->id,
            'slug' => $this->slug,
            'title' => $this->title,
            'subtitle' => $this->subtitle,
            'author' => $this->whenLoaded('authors', fn () => $this->authorNames()),
            'authors' => $this->whenLoaded('authors', fn () => $this->authors->map(fn ($a) => ['name' => $a->name, 'slug' => $a->slug])),
            'publisher' => $this->whenLoaded('publisher', fn () => $this->publisher?->name),
            'isbn' => $this->isbn,
            'published_year' => $this->published_year,
            'pages' => $this->pages,
            'language' => $this->language,
            'description' => $this->when($request->routeIs('*.show'), $this->description),
            'excerpt' => str($this->description ?? '')->limit(160)->value(),
            'cover_url' => $this->coverImageUrl(),
            'category' => $this->whenLoaded('categories', fn () => $this->categories->first()?->name),
            'categories' => $this->whenLoaded('categories', fn () => $this->categories->map(fn ($c) => ['name' => $c->name, 'slug' => $c->slug])),
            'is_featured' => $this->is_featured,
            'copies_total' => $this->copies_total ?? null,
            'copies_available' => $available,
            'is_available' => $available === null ? null : $available > 0,
            'rating' => $this->rating_avg !== null ? round((float) $this->rating_avg, 1) : null,
            'rating_count' => $this->rating_count ?? 0,
            'loans_count' => $this->loans_count ?? 0,
            'has_digital' => isset($this->chapters_count) ? $this->chapters_count > 0 : null,
            'is_favorite' => $this->when(isset($this->is_favorite), fn () => (bool) $this->is_favorite),
        ];
    }
}
