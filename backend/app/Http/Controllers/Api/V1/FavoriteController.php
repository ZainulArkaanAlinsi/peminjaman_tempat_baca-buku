<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Models\Favorite;
use App\Services\CatalogQuery;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class FavoriteController extends Controller
{
    public function index(Request $request, CatalogQuery $catalog): AnonymousResourceCollection
    {
        return BookResource::collection(
            $catalog->base($request->user())
                ->whereHas('favorites', fn ($f) => $f->where('user_id', $request->user()->id))
                ->orderBy('title')
                ->paginate(40)
        );
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate(['book_id' => ['required', 'integer', 'exists:books,id']]);
        Favorite::firstOrCreate(['user_id' => $request->user()->id, 'book_id' => $data['book_id']]);

        return response()->json(['message' => 'Disimpan ke favorit.', 'is_favorite' => true], 201);
    }

    public function destroy(Request $request, Book $book): JsonResponse
    {
        Favorite::where('user_id', $request->user()->id)->where('book_id', $book->id)->delete();

        return response()->json(['message' => 'Dihapus dari favorit.', 'is_favorite' => false]);
    }
}
