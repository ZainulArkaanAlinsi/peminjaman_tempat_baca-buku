<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Models\Book;
use App\Models\Review;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\ValidationException;

class ReviewController extends Controller
{
    public function index(Book $book): AnonymousResourceCollection
    {
        return ReviewResource::collection(
            $book->visibleReviews()->with('user:id,name')->latest()->paginate(20)
        );
    }

    public function store(Request $request, Book $book): ReviewResource
    {
        $data = $this->validated($request);

        if (Review::where('user_id', $request->user()->id)->where('book_id', $book->id)->exists()) {
            throw ValidationException::withMessages(['rating' => 'Kamu sudah mengulas buku ini. Ubah ulasan yang ada.']);
        }

        $review = $book->reviews()->create([...$data, 'user_id' => $request->user()->id]);

        return new ReviewResource($review->load('user:id,name'));
    }

    public function update(Request $request, Review $review): ReviewResource
    {
        abort_unless($review->user_id === $request->user()->id, 403);
        $review->update($this->validated($request));

        return new ReviewResource($review->load('user:id,name'));
    }

    public function destroy(Request $request, Review $review): JsonResponse
    {
        abort_unless($review->user_id === $request->user()->id || $request->user()->isAdmin(), 403);
        $review->delete();

        return response()->json(['message' => 'Ulasan dihapus.']);
    }

    private function validated(Request $request): array
    {
        return $request->validate([
            'rating' => ['required', 'integer', 'between:1,5'],
            'body' => ['nullable', 'string', 'max:2000'],
        ]);
    }
}
