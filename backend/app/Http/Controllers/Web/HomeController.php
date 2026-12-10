<?php

namespace App\Http\Controllers\Web;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use App\Models\LibrarySetting;
use App\Models\Loan;
use App\Models\User;
use App\Services\CatalogQuery;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class HomeController extends Controller
{
    public function __invoke(Request $request, CatalogQuery $catalog): Response
    {
        $viewer = $request->user();

        return Inertia::render('public/home', [
            'featured' => BookResource::collection($catalog->base($viewer)->where('is_featured', true)->latest('id')->limit(8)->get()),
            'popular' => BookResource::collection($catalog->base($viewer)->orderByDesc('loans_count')->orderBy('title')->limit(10)->get()),
            'latest' => BookResource::collection($catalog->base($viewer)->latest('id')->limit(10)->get()),
            'readable' => BookResource::collection($catalog->base($viewer)->has('chapters')->limit(6)->get()),
            'categories' => Category::query()->withCount('books')->orderByDesc('books_count')->get(['id', 'name', 'slug', 'description'])
                ->map(fn ($c) => ['name' => $c->name, 'slug' => $c->slug, 'description' => $c->description, 'books_count' => $c->books_count]),
            'stats' => [
                'books' => Book::count(),
                'copies_available' => BookCopy::where('status', CopyStatus::Available->value)->count(),
                'members' => User::where('role', UserRole::Member->value)->count(),
                'loans_completed' => Loan::where('status', LoanStatus::Returned->value)->count(),
            ],
            'rules' => self::rules(),
        ]);
    }

    /** @return array{loan_days: int, max_active_loans: int, pickup_days: int} */
    public static function rules(): array
    {
        return [
            'loan_days' => LibrarySetting::int('loan_days'),
            'max_active_loans' => LibrarySetting::int('max_active_loans'),
            'pickup_days' => LibrarySetting::int('pickup_days'),
        ];
    }
}
