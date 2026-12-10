<?php

namespace App\Services;

use App\Enums\CopyStatus;
use App\Models\Author;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;

/**
 * Imports the full text of a public-domain book (plain text) and splits it into chapters,
 * so members can read it in the app. Only for works whose copyright has expired.
 */
class PublicDomainImporter
{
    public function import(int $gutenbergId, string $title, string $author, Category $category, ?string $isbn = null): Book
    {
        $text = Http::withHeaders(['User-Agent' => 'BukuSiapPinjam/2.0'])
            ->timeout(60)->retry(2, 1000)
            ->get("https://www.gutenberg.org/cache/epub/{$gutenbergId}/pg{$gutenbergId}.txt")
            ->throw()
            ->body();

        $chapters = $this->split($this->stripLicense($text));

        return DB::transaction(function () use ($title, $author, $category, $isbn, $chapters) {
            $book = Book::where('title', $title)->first() ?? Book::create([
                'title' => $title,
                'slug' => Str::slug($title).'-domain-publik',
                'isbn' => $isbn,
                'language' => 'en',
                'description' => "Edisi digital domain publik dari \"{$title}\" karya {$author}. Bisa dibaca langsung di aplikasi, tersedia juga eksemplar cetak untuk dipinjam.",
            ]);

            if (! $book->authors()->exists()) {
                $a = Author::firstOrCreate(['slug' => Str::slug($author)], ['name' => $author]);
                $book->authors()->attach($a->id, ['position' => 0]);
            }
            $book->categories()->syncWithoutDetaching([$category->id]);
            if (! $book->copies()->exists()) {
                BookCopy::create(['book_id' => $book->id, 'code' => sprintf('BSP-%06d-01', $book->id), 'status' => CopyStatus::Available]);
            }

            $book->chapters()->delete();
            foreach ($chapters as $i => $chapter) {
                $book->chapters()->create(['position' => $i + 1, 'title' => $chapter['title'], 'body' => $chapter['body']]);
            }

            return $book;
        });
    }

    private function stripLicense(string $text): string
    {
        $text = str_replace("\r\n", "\n", $text);
        if (preg_match('/\*\*\* ?START OF (THE|THIS) PROJECT GUTENBERG EBOOK[^\n]*\n(.*)\*\*\* ?END OF (THE|THIS) PROJECT GUTENBERG EBOOK/si', $text, $m)) {
            return trim($m[2]);
        }

        return trim($text);
    }

    /** @return list<array{title: string, body: string}> */
    private function split(string $text): array
    {
        // Headings: "CHAPTER IV.", "ADVENTURE II. THE RED-HEADED LEAGUE" or "III. A CASE OF IDENTITY".
        $parts = preg_split('/^\s*((?:CHAPTER|ADVENTURE)\s+[IVXLC\d]+\.?[^\n]*|[IVXLC]{1,6}\.\s+[A-Z][A-Z ,\'’\-]{3,})\s*$/m', $text, -1, PREG_SPLIT_DELIM_CAPTURE);
        $chapters = [];
        for ($i = 1; $i < count($parts) - 1; $i += 2) {
            $body = trim($parts[$i + 1]);
            if (mb_strlen($body) < 200) {
                continue; // table-of-contents entries
            }
            $paragraphs = array_filter(array_map('trim', preg_split("/\n{2,}/", $body)));
            $html = implode('', array_map(
                fn ($p) => '<p>'.e(preg_replace('/\s*\n\s*/', ' ', $p)).'</p>',
                $paragraphs,
            ));
            $chapters[] = ['title' => Str::title(Str::lower(trim($parts[$i], " .\n"))), 'body' => $html];
        }

        return $chapters;
    }
}
