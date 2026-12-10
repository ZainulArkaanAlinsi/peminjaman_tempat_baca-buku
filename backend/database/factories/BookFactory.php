<?php

namespace Database\Factories;

use App\Enums\CopyStatus;
use App\Models\Author;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/** @extends Factory<Book> */
class BookFactory extends Factory
{
    public function definition(): array
    {
        $title = rtrim($this->faker->unique()->sentence(3), '.');

        return [
            'title' => $title,
            'slug' => Str::slug($title).'-'.Str::lower(Str::random(4)),
            'isbn' => $this->faker->unique()->isbn13(),
            'published_year' => $this->faker->numberBetween(1950, 2025),
            'pages' => $this->faker->numberBetween(80, 700),
            'language' => 'id',
            'description' => $this->faker->paragraph(4),
        ];
    }

    public function withCopies(int $count = 2, CopyStatus $status = CopyStatus::Available): static
    {
        return $this->afterCreating(function (Book $book) use ($count, $status) {
            for ($i = 1; $i <= $count; $i++) {
                BookCopy::create([
                    'book_id' => $book->id,
                    'code' => sprintf('BSP-%06d-%02d', $book->id, $i),
                    'status' => $status,
                ]);
            }
        });
    }

    public function withAuthor(?string $name = null): static
    {
        return $this->afterCreating(function (Book $book) use ($name) {
            $name ??= $this->faker->name();
            $author = Author::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name]);
            $book->authors()->attach($author->id, ['position' => 0]);
        });
    }

    public function inCategory(Category $category): static
    {
        return $this->afterCreating(fn (Book $book) => $book->categories()->attach($category->id));
    }
}
