<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\ReadingProgress;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class ReaderController extends Controller
{
    public function show(Request $request, Book $book, ?int $position = null): Response|RedirectResponse
    {
        $total = $book->chapters()->count();
        abort_if($total === 0, 404);

        $progress = ReadingProgress::firstWhere(['user_id' => $request->user()->id, 'book_id' => $book->id]);
        $position ??= $progress?->chapter_position ?? 1;
        $chapter = $book->chapters()->where('position', $position)->first();
        if (! $chapter) {
            return redirect()->route('reader.show', [$book, 1]);
        }

        ReadingProgress::updateOrCreate(
            ['user_id' => $request->user()->id, 'book_id' => $book->id],
            ['chapter_position' => $position, 'percent' => (int) round($position / $total * 100)],
        );

        return Inertia::render('public/reader', [
            'book' => ['title' => $book->title, 'slug' => $book->slug, 'author' => $book->load('authors')->authorNames()],
            'chapter' => ['position' => $chapter->position, 'title' => $chapter->title, 'body' => $chapter->body],
            'chapters' => $book->chapters()->get(['position', 'title']),
            'total' => $total,
        ]);
    }
}
