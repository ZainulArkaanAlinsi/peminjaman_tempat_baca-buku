<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Services\CatalogImporter;
use App\Services\PublicDomainImporter;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;
use Throwable;

/** Real bibliographic data from Open Library, plus a few public-domain books with full text. */
class CatalogSeeder extends Seeder
{
    /** category => [description, Open Library search params] */
    private const CATEGORIES = [
        'Sastra Indonesia' => ['Novel dan cerita dari penulis Indonesia.', ['q' => 'language:ind', 'subject' => 'fiction']],
        'Fiksi' => ['Novel dan cerita pendek dari seluruh dunia.', ['subject' => 'fiction', 'q' => 'first_publish_year:[1990 TO 2024]']],
        'Fantasi' => ['Dunia rekaan, sihir, dan petualangan.', ['subject' => 'fantasy']],
        'Misteri' => ['Detektif, thriller, dan teka-teki.', ['subject' => 'mystery']],
        'Sains' => ['Ilmu pengetahuan populer untuk semua pembaca.', ['subject' => 'popular science']],
        'Sejarah' => ['Peristiwa dan peradaban dari masa ke masa.', ['subject' => 'world history']],
        'Biografi' => ['Kisah hidup tokoh-tokoh berpengaruh.', ['subject' => 'autobiography']],
        'Bisnis' => ['Manajemen, keuangan, dan kewirausahaan.', ['subject' => 'business']],
        'Teknologi' => ['Komputer, pemrograman, dan dunia digital.', ['subject' => 'computer programming']],
        'Psikologi' => ['Pikiran, perilaku, dan pengembangan diri.', ['subject' => 'psychology']],
        'Filsafat' => ['Gagasan besar tentang hidup dan pengetahuan.', ['subject' => 'philosophy']],
        'Anak' => ['Bacaan untuk pembaca muda.', ['subject' => 'juvenile fiction']],
    ];

    private const PUBLIC_DOMAIN = [
        [1342, 'Pride and Prejudice', 'Jane Austen'],
        [11, "Alice's Adventures in Wonderland", 'Lewis Carroll'],
        [1661, 'The Adventures of Sherlock Holmes', 'Arthur Conan Doyle'],
    ];

    public function run(CatalogImporter $importer, PublicDomainImporter $publicDomain): void
    {
        foreach (self::CATEGORIES as $name => [$description, $params]) {
            $category = Category::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name, 'description' => $description]);
            try {
                $count = $importer->importSearch($category, $params, 8, ($category->id % 3) + 1);
                $this->command?->info("{$name}: {$count} buku");
            } catch (Throwable $e) {
                $this->command?->warn("{$name}: impor gagal ({$e->getMessage()})");
            }
        }

        $classics = Category::firstOrCreate(['slug' => 'klasik'], ['name' => 'Klasik', 'description' => 'Karya klasik domain publik yang bisa dibaca langsung di aplikasi.']);
        foreach (self::PUBLIC_DOMAIN as [$id, $title, $author]) {
            try {
                $book = $publicDomain->import($id, $title, $author, $classics);
                $this->command?->info("{$title}: {$book->chapters()->count()} bab");
            } catch (Throwable $e) {
                $this->command?->warn("{$title}: impor teks gagal ({$e->getMessage()})");
            }
        }

        \App\Models\Book::query()->inRandomOrder()->limit(8)->update(['is_featured' => true]);
    }
}
