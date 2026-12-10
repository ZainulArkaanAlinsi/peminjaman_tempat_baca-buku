<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Models\Author;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use App\Models\Publisher;
use Illuminate\Http\Client\Pool;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;

/**
 * Imports real bibliographic records (title, authors, ISBN, publisher, year, cover, description)
 * from the public Open Library API. Used to seed the catalogue; admins manage it afterwards.
 */
class CatalogImporter
{
    private const BASE = 'https://openlibrary.org';

    private const FIELDS = 'key,title,subtitle,author_name,isbn,first_publish_year,publisher,number_of_pages_median,cover_i,language';

    /**
     * @param  array<string, mixed>  $params  Open Library search parameters, e.g. ['subject' => 'fantasy']
     * @return int number of new books
     */
    public function importSearch(Category $category, array $params, int $limit = 8, int $copies = 2): int
    {
        $response = $this->http()->get(self::BASE.'/search.json', [
            ...$params,
            'fields' => self::FIELDS,
            'limit' => $limit * 2,
            'sort' => $params['sort'] ?? 'editions',
        ]);
        $response->throw();

        $docs = collect($response->json('docs', []))
            ->filter(fn ($d) => ! empty($d['cover_i']) && ! empty($d['isbn']) && ! empty($d['author_name']))
            ->take($limit)
            ->values();

        $descriptions = $this->descriptions($docs->pluck('key')->all());

        $created = 0;
        foreach ($docs as $doc) {
            $created += $this->store($doc, $category, $descriptions[$doc['key']] ?? null, $copies) ? 1 : 0;
        }

        return $created;
    }

    private function store(array $doc, Category $category, ?string $description, int $copies): bool
    {
        $isbn = $this->pickIsbn($doc['isbn']);
        if (Book::withTrashed()->where('isbn', $isbn)->exists()) {
            Book::where('isbn', $isbn)->first()?->categories()->syncWithoutDetaching([$category->id]);

            return false;
        }

        return DB::transaction(function () use ($doc, $category, $description, $copies, $isbn) {
            $publisherName = $doc['publisher'][0] ?? null;
            $publisher = $publisherName
                ? Publisher::firstOrCreate(['slug' => Str::slug(Str::limit($publisherName, 80, ''))], ['name' => Str::limit($publisherName, 120, '')])
                : null;

            $book = Book::create([
                'title' => Str::limit($doc['title'], 250, ''),
                'subtitle' => isset($doc['subtitle']) ? Str::limit($doc['subtitle'], 250, '') : null,
                'slug' => $this->uniqueSlug($doc['title']),
                'isbn' => $isbn,
                'publisher_id' => $publisher?->id,
                'published_year' => $doc['first_publish_year'] ?? null,
                'pages' => $doc['number_of_pages_median'] ?? null,
                'language' => in_array('ind', $doc['language'] ?? [], true) ? 'id' : 'en',
                'description' => $description,
                'cover_url' => "https://covers.openlibrary.org/b/id/{$doc['cover_i']}-L.jpg",
            ]);

            foreach (collect($doc['author_name'])->unique(fn ($n) => Str::slug($n))->take(3)->values() as $i => $name) {
                $author = Author::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name]);
                $book->authors()->attach($author->id, ['position' => $i]);
            }
            $book->categories()->attach($category->id);

            for ($i = 1; $i <= $copies; $i++) {
                BookCopy::create([
                    'book_id' => $book->id,
                    'code' => sprintf('BSP-%06d-%02d', $book->id, $i),
                    'status' => CopyStatus::Available,
                ]);
            }

            return true;
        });
    }

    /** @return array<string, string> work key => description */
    private function descriptions(array $keys): array
    {
        if (! $keys) {
            return [];
        }

        $responses = Http::pool(fn (Pool $pool) => array_map(
            fn ($key) => $pool->as($key)->withHeaders($this->headers())->timeout(20)->get(self::BASE.$key.'.json'),
            $keys,
        ));

        $out = [];
        foreach ($responses as $key => $res) {
            if (! $res instanceof \Illuminate\Http\Client\Response || ! $res->successful()) {
                continue;
            }
            $desc = $res->json('description');
            $text = is_array($desc) ? ($desc['value'] ?? null) : $desc;
            if (is_string($text) && trim($text) !== '') {
                // Drop Open Library's trailing source notes and markdown links.
                $text = preg_replace('/\(\[source\]\[\d+\]\)|\[\d+\]:\s*\S+|-{3,}.*$/s', '', $text);
                $out[$key] = trim(Str::limit(trim($text), 2000));
            }
        }

        return $out;
    }

    private function pickIsbn(array $isbns): string
    {
        $isbn13 = collect($isbns)->first(fn ($i) => strlen($i) === 13 && str_starts_with($i, '978'));

        return $isbn13 ?? $isbns[0];
    }

    private function uniqueSlug(string $title): string
    {
        $base = Str::slug(Str::limit($title, 80, '')) ?: 'buku';
        $slug = $base;
        $n = 2;
        while (Book::withTrashed()->where('slug', $slug)->exists()) {
            $slug = "{$base}-{$n}";
            $n++;
        }

        return $slug;
    }

    private function http()
    {
        return Http::withHeaders($this->headers())->connectTimeout(15)->timeout(120)->retry(3, 2000);
    }

    private function headers(): array
    {
        return ['User-Agent' => 'BukuSiapPinjam/2.0 (catalogue seeder)'];
    }
}
