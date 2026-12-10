<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Models\AuditLog;
use App\Models\Author;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use App\Models\Publisher;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class BookAdminService
{
    public const CSV_COLUMNS = ['title', 'authors', 'isbn', 'publisher', 'published_year', 'pages', 'categories', 'copies', 'description'];

    public function save(Book $book, array $data, ?UploadedFile $cover = null): Book
    {
        return DB::transaction(function () use ($book, $data, $cover) {
            $isNew = ! $book->exists;
            $publisher = ! empty($data['publisher'])
                ? Publisher::firstOrCreate(['slug' => Str::slug($data['publisher'])], ['name' => $data['publisher']])
                : null;

            $book->fill([
                'title' => $data['title'],
                'subtitle' => $data['subtitle'] ?? null,
                'isbn' => isset($data['isbn']) ? str_replace('-', '', $data['isbn']) : null,
                'publisher_id' => $publisher?->id,
                'published_year' => $data['published_year'] ?? null,
                'pages' => $data['pages'] ?? null,
                'language' => $data['language'] ?? 'id',
                'description' => $data['description'] ?? null,
                'is_featured' => (bool) ($data['is_featured'] ?? false),
            ]);
            if ($isNew) {
                $book->slug = $this->uniqueSlug($data['title']);
            }

            if ($cover) {
                $disk = Storage::disk(config('filesystems.covers_disk', 'public'));
                $old = $book->cover_path;
                $book->cover_path = $cover->storePublicly('covers', ['disk' => config('filesystems.covers_disk', 'public')]);
                if ($old) {
                    $disk->delete($old);
                }
            }
            $book->save();

            $authorIds = collect($data['authors'] ?? [])->map(fn ($name) => trim($name))->filter()->unique()->values()
                ->mapWithKeys(fn ($name, $i) => [
                    Author::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name])->id => ['position' => $i],
                ]);
            $book->authors()->sync($authorIds);
            if (array_key_exists('categories', $data)) {
                $book->categories()->sync($data['categories'] ?? []);
            }

            AuditLog::record($isNew ? 'book.created' : 'book.updated', $book, ['title' => $book->title]);

            return $book;
        });
    }

    public function addCopies(Book $book, int $count, ?string $shelf = null): void
    {
        if ($count < 1) {
            return;
        }
        DB::transaction(function () use ($book, $count, $shelf) {
            // Lock the book row so concurrent "add copies" calls cannot pick the same code numbers.
            Book::query()->whereKey($book->id)->lockForUpdate()->first();
            $next = (int) BookCopy::where('book_id', $book->id)->count() + 1;
            for ($i = 0; $i < $count; $i++) {
                do {
                    $code = sprintf('BSP-%06d-%02d', $book->id, $next++);
                } while (BookCopy::where('code', $code)->exists());
                BookCopy::create(['book_id' => $book->id, 'code' => $code, 'status' => CopyStatus::Available, 'shelf' => $shelf]);
            }
            AuditLog::record('copy.added', $book, ['count' => $count]);
        });
    }

    /** @return array{0: int, 1: int, 2: list<int>} created, skipped, row numbers with errors */
    public function importCsv(string $path): array
    {
        $handle = fopen($path, 'r');
        $header = array_map(fn ($h) => Str::lower(trim((string) $h)), fgetcsv($handle) ?: []);
        $created = $skipped = 0;
        $errors = [];
        $row = 1;

        while (($line = fgetcsv($handle)) !== false) {
            $row++;
            $r = array_combine($header, array_pad($line, count($header), null)) ?: [];
            $title = trim((string) ($r['title'] ?? ''));
            $authors = array_filter(array_map('trim', explode(';', (string) ($r['authors'] ?? ''))));
            if ($title === '' || ! $authors) {
                $errors[] = $row;

                continue;
            }
            $isbn = preg_replace('/[^0-9Xx]/', '', (string) ($r['isbn'] ?? '')) ?: null;
            if ($isbn && Book::withTrashed()->where('isbn', $isbn)->exists()) {
                $skipped++;

                continue;
            }
            $categories = collect(explode(';', (string) ($r['categories'] ?? '')))->map(fn ($c) => trim($c))->filter()
                ->map(fn ($name) => Category::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name])->id)->all();

            $book = $this->save(new Book, [
                'title' => Str::limit($title, 250, ''),
                'authors' => $authors,
                'isbn' => $isbn,
                'publisher' => trim((string) ($r['publisher'] ?? '')) ?: null,
                'published_year' => is_numeric($r['published_year'] ?? null) ? (int) $r['published_year'] : null,
                'pages' => is_numeric($r['pages'] ?? null) ? (int) $r['pages'] : null,
                'description' => $r['description'] ?? null,
                'categories' => $categories,
                'language' => 'id',
            ]);
            $this->addCopies($book, max(0, min(50, (int) ($r['copies'] ?? 1))));
            $created++;
        }
        fclose($handle);

        return [$created, $skipped, $errors];
    }

    private function uniqueSlug(string $title): string
    {
        $base = Str::slug(Str::limit($title, 80, '')) ?: 'buku';
        $slug = $base;
        $n = 2;
        while (Book::withTrashed()->where('slug', $slug)->exists()) {
            $slug = $base.'-'.$n++;
        }

        return $slug;
    }
}
