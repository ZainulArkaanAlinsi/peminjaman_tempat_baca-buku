<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Models\AuditLog;
use App\Models\Review;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class ReviewController extends Controller
{
    public function index(Request $request): Response
    {
        $hidden = $request->boolean('hidden');

        return Inertia::render('admin/reviews', [
            'reviews' => ReviewResource::collection(
                Review::query()->with(['user:id,name', 'book.authors'])->where('is_hidden', $hidden)->latest()->paginate(25)->withQueryString()
            ),
            'filters' => ['hidden' => $hidden],
        ]);
    }

    public function toggle(Review $review): RedirectResponse
    {
        $review->update(['is_hidden' => ! $review->is_hidden]);
        AuditLog::record($review->is_hidden ? 'review.hidden' : 'review.shown', $review);

        return back()->with('success', $review->is_hidden ? 'Ulasan disembunyikan dari publik.' : 'Ulasan ditampilkan lagi.');
    }

    public function destroy(Review $review): RedirectResponse
    {
        $review->delete();
        AuditLog::record('review.deleted', null, ['review_id' => $review->id]);

        return back()->with('success', 'Ulasan dihapus.');
    }
}
