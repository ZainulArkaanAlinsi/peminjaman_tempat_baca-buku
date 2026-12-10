<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\Bookmark;
use App\Models\ReadingProgress;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Digital reading for books whose content the library is allowed to distribute (uploaded by admins). */
class ReadingController extends Controller
{
    public function chapters(Book $book): JsonResponse
    {
        return response()->json([
            'data' => $book->chapters()->get(['id', 'position', 'title'])->map(fn ($c) => [
                'position' => $c->position,
                'title' => $c->title,
            ]),
        ]);
    }

    public function chapter(Book $book, int $position): JsonResponse
    {
        $chapter = $book->chapters()->where('position', $position)->firstOrFail();

        return response()->json(['data' => [
            'position' => $chapter->position,
            'title' => $chapter->title,
            'body' => $chapter->body,
            'total' => $book->chapters()->count(),
        ]]);
    }

    public function history(Request $request): JsonResponse
    {
        $items = ReadingProgress::where('user_id', $request->user()->id)
            ->with('book:id,slug,title,cover_url,cover_path')
            ->latest('updated_at')
            ->limit(50)
            ->get();

        return response()->json(['data' => $items->map(fn ($p) => [
            'book' => ['slug' => $p->book?->slug, 'title' => $p->book?->title, 'cover_url' => $p->book?->coverImageUrl()],
            'chapter_position' => $p->chapter_position,
            'percent' => $p->percent,
            'updated_at' => $p->updated_at?->toIso8601String(),
        ])]);
    }

    public function progress(Request $request, Book $book): JsonResponse
    {
        $p = ReadingProgress::where('user_id', $request->user()->id)->where('book_id', $book->id)->first();

        return response()->json(['data' => [
            'chapter_position' => $p?->chapter_position ?? 1,
            'percent' => $p?->percent ?? 0,
        ]]);
    }

    public function saveProgress(Request $request, Book $book): JsonResponse
    {
        $data = $request->validate([
            'chapter_position' => ['required', 'integer', 'min:1', 'max:5000'],
            'percent' => ['required', 'integer', 'between:0,100'],
        ]);

        $p = ReadingProgress::updateOrCreate(
            ['user_id' => $request->user()->id, 'book_id' => $book->id],
            $data,
        );

        return response()->json(['data' => ['chapter_position' => $p->chapter_position, 'percent' => $p->percent]]);
    }

    public function bookmarks(Request $request, Book $book): JsonResponse
    {
        return response()->json([
            'data' => Bookmark::where('user_id', $request->user()->id)->where('book_id', $book->id)
                ->orderBy('chapter_position')->get(['id', 'chapter_position', 'note', 'created_at']),
        ]);
    }

    public function addBookmark(Request $request, Book $book): JsonResponse
    {
        $data = $request->validate([
            'chapter_position' => ['required', 'integer', 'min:1', 'max:5000'],
            'note' => ['nullable', 'string', 'max:500'],
        ]);

        $bookmark = Bookmark::create([...$data, 'user_id' => $request->user()->id, 'book_id' => $book->id]);

        return response()->json(['data' => $bookmark->only('id', 'chapter_position', 'note', 'created_at')], 201);
    }

    public function deleteBookmark(Request $request, Bookmark $bookmark): JsonResponse
    {
        abort_unless($bookmark->user_id === $request->user()->id, 404);
        $bookmark->delete();

        return response()->json(['message' => 'Penanda dihapus.']);
    }
}
