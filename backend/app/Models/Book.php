<?php

namespace App\Models;

use App\Enums\CopyStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Facades\Storage;

class Book extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'title', 'slug', 'subtitle', 'isbn', 'publisher_id', 'published_year', 'pages',
        'language', 'description', 'cover_path', 'cover_url', 'is_featured',
    ];

    protected function casts(): array
    {
        return ['is_featured' => 'boolean'];
    }

    public function getRouteKeyName(): string
    {
        return 'slug';
    }

    public function publisher(): BelongsTo
    {
        return $this->belongsTo(Publisher::class);
    }

    public function authors(): BelongsToMany
    {
        return $this->belongsToMany(Author::class)->withPivot('position')->orderByPivot('position');
    }

    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(Category::class);
    }

    public function copies(): HasMany
    {
        return $this->hasMany(BookCopy::class);
    }

    public function loans(): HasMany
    {
        return $this->hasMany(Loan::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    public function visibleReviews(): HasMany
    {
        return $this->hasMany(Review::class)->where('is_hidden', false);
    }

    public function chapters(): HasMany
    {
        return $this->hasMany(Chapter::class)->orderBy('position');
    }

    public function favorites(): HasMany
    {
        return $this->hasMany(Favorite::class);
    }

    /** Adds copies_total, copies_available, loans_count, rating_avg, rating_count. */
    public function scopeWithStats(Builder $query): Builder
    {
        return $query
            ->withCount([
                'copies as copies_total' => fn ($q) => $q->where('status', '!=', CopyStatus::Lost->value),
                'copies as copies_available' => fn ($q) => $q->where('status', CopyStatus::Available->value),
                'loans as loans_count' => fn ($q) => $q->whereNotIn('status', ['rejected', 'cancelled']),
                'visibleReviews as rating_count',
            ])
            ->withAvg('visibleReviews as rating_avg', 'rating');
    }

    /** Case-insensitive search across title, subtitle, ISBN, author and publisher. */
    public function scopeSearch(Builder $query, ?string $term): Builder
    {
        $term = trim((string) $term);
        if ($term === '') {
            return $query;
        }
        $like = '%'.mb_strtolower($term).'%';

        return $query->where(function (Builder $q) use ($like, $term) {
            $q->whereRaw('lower(title) like ?', [$like])
                ->orWhereRaw('lower(subtitle) like ?', [$like])
                ->orWhere('isbn', str_replace('-', '', $term))
                ->orWhereHas('authors', fn ($a) => $a->whereRaw('lower(name) like ?', [$like]))
                ->orWhereHas('publisher', fn ($p) => $p->whereRaw('lower(name) like ?', [$like]));
        });
    }

    public function coverImageUrl(): ?string
    {
        if ($this->cover_path) {
            return Storage::disk(config('filesystems.covers_disk', 'public'))->url($this->cover_path);
        }

        return $this->cover_url;
    }

    public function authorNames(): string
    {
        return $this->authors->pluck('name')->join(', ');
    }
}
