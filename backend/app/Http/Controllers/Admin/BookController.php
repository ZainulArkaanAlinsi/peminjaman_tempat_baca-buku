<?php

namespace App\Http\Controllers\Admin;

use App\Enums\CopyStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\BookResource;
use App\Models\AuditLog;
use App\Models\Author;
use App\Models\Book;
use App\Models\BookCopy;
use App\Models\Category;
use App\Models\Publisher;
use App\Services\BookAdminService;
use App\Services\CatalogQuery;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;
use Symfony\Component\HttpFoundation\StreamedResponse;

class BookController extends Controller
{
    public function __construct(private BookAdminService $books) {}

    public function index(Request $request, CatalogQuery $catalog): Response
    {
        $filters = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'category' => ['nullable', 'string', 'max:80'],
            'trashed' => ['nullable', 'boolean'],
        ]);
        $query = $catalog->query(['q' => $filters['q'] ?? null, 'category' => $filters['category'] ?? null, 'sort' => 'newest'], null);
        if (! empty($filters['trashed'])) {
            $query->onlyTrashed();
        }

        return Inertia::render('admin/books/index', [
            'books' => BookResource::collection($query->paginate(25)->withQueryString()),
            'filters' => ['q' => $filters['q'] ?? '', 'category' => $filters['category'] ?? '', 'trashed' => (bool) ($filters['trashed'] ?? false)],
            'categories' => Category::orderBy('name')->get(['name', 'slug']),
        ]);
    }

    public function create(): Response
    {
        return Inertia::render('admin/books/form', ['book' => null, 'copies' => [], ...$this->options()]);
    }

    public function store(Request $request): RedirectResponse
    {
        $book = $this->books->save(new Book, $this->validated($request), $request->file('cover'));
        $this->books->addCopies($book, (int) $request->input('initial_copies', 1));

        return redirect()->route('admin.books.edit', $book)->with('success', 'Buku ditambahkan ke katalog.');
    }

    public function edit(Book $book): Response
    {
        $book->load(['authors', 'categories', 'publisher']);

        return Inertia::render('admin/books/form', [
            'book' => [
                ...$book->only('id', 'slug', 'title', 'subtitle', 'isbn', 'published_year', 'pages', 'language', 'description', 'is_featured'),
                'cover_url' => $book->coverImageUrl(),
                'authors' => $book->authors->pluck('name'),
                'categories' => $book->categories->pluck('id'),
                'publisher' => $book->publisher?->name,
                'chapters_count' => $book->chapters()->count(),
            ],
            'copies' => $book->copies()->orderBy('code')->get()->map(fn ($c) => [
                'id' => $c->id, 'code' => $c->code, 'status' => $c->status->value, 'status_label' => $c->status->label(), 'shelf' => $c->shelf, 'notes' => $c->notes,
            ]),
            ...$this->options(),
        ]);
    }

    public function update(Request $request, Book $book): RedirectResponse
    {
        $this->books->save($book, $this->validated($request, $book), $request->file('cover'));

        return back()->with('success', 'Perubahan disimpan.');
    }

    public function destroy(Book $book): RedirectResponse
    {
        if ($book->copies()->where('status', CopyStatus::OnLoan->value)->exists()) {
            return back()->with('error', 'Buku masih dipinjam. Selesaikan peminjaman aktif sebelum menghapus.');
        }
        $book->delete();
        AuditLog::record('book.deleted', $book, ['title' => $book->title]);

        return redirect()->route('admin.books.index')->with('success', 'Buku dipindahkan ke arsip. Bisa dipulihkan kapan saja.');
    }

    public function restore(int $id): RedirectResponse
    {
        $book = Book::onlyTrashed()->findOrFail($id);
        $book->restore();
        AuditLog::record('book.restored', $book, ['title' => $book->title]);

        return back()->with('success', 'Buku dipulihkan ke katalog.');
    }

    public function addCopies(Request $request, Book $book): RedirectResponse
    {
        $data = $request->validate(['count' => ['required', 'integer', 'between:1,50'], 'shelf' => ['nullable', 'string', 'max:40']]);
        $this->books->addCopies($book, $data['count'], $data['shelf'] ?? null);

        return back()->with('success', "{$data['count']} eksemplar ditambahkan.");
    }

    public function updateCopy(Request $request, BookCopy $copy): RedirectResponse
    {
        $data = $request->validate([
            'status' => ['required', Rule::in(['available', 'maintenance', 'lost'])],
            'shelf' => ['nullable', 'string', 'max:40'],
            'notes' => ['nullable', 'string', 'max:500'],
        ]);
        if ($copy->status === CopyStatus::OnLoan) {
            return back()->with('error', 'Eksemplar sedang dipinjam. Konfirmasi pengembalian dulu.');
        }
        $copy->update($data);
        AuditLog::record('copy.updated', $copy, $data);

        return back()->with('success', "Eksemplar {$copy->code} diperbarui.");
    }

    public function destroyCopy(BookCopy $copy): RedirectResponse
    {
        if ($copy->status === CopyStatus::OnLoan) {
            return back()->with('error', 'Eksemplar sedang dipinjam dan tidak bisa dihapus.');
        }
        if ($copy->loans()->exists()) {
            $copy->update(['status' => CopyStatus::Lost]);

            return back()->with('success', 'Eksemplar punya riwayat pinjam, jadi ditandai hilang agar riwayat tetap utuh.');
        }
        $copy->delete();
        AuditLog::record('copy.deleted', null, ['code' => $copy->code]);

        return back()->with('success', 'Eksemplar dihapus.');
    }

    public function export(): StreamedResponse
    {
        return response()->streamDownload(function () {
            $out = fopen('php://output', 'w');
            fputcsv($out, BookAdminService::CSV_COLUMNS);
            Book::query()->with(['authors', 'categories', 'publisher'])->withCount('copies')->chunk(300, function ($books) use ($out) {
                foreach ($books as $b) {
                    fputcsv($out, [
                        $b->title, $b->authors->pluck('name')->join('; '), $b->isbn, $b->publisher?->name,
                        $b->published_year, $b->pages, $b->categories->pluck('name')->join('; '), $b->copies_count, $b->description,
                    ]);
                }
            });
            fclose($out);
        }, 'katalog-'.now()->format('Ymd').'.csv', ['Content-Type' => 'text/csv']);
    }

    public function import(Request $request): RedirectResponse
    {
        $request->validate(['file' => ['required', 'file', 'mimes:csv,txt', 'max:2048']]);
        [$created, $skipped, $errors] = $this->books->importCsv($request->file('file')->getRealPath());
        $message = "{$created} buku diimpor, {$skipped} dilewati (ISBN sudah ada).";
        if ($errors) {
            $message .= ' Baris bermasalah: '.implode(', ', array_slice($errors, 0, 10)).'.';
        }

        return back()->with($errors ? 'error' : 'success', $message);
    }

    private function options(): array
    {
        return [
            'categories' => Category::orderBy('name')->get(['id', 'name']),
            'authors' => Author::orderBy('name')->limit(1000)->pluck('name'),
            'publishers' => Publisher::orderBy('name')->limit(1000)->pluck('name'),
        ];
    }

    private function validated(Request $request, ?Book $book = null): array
    {
        return $request->validate([
            'title' => ['required', 'string', 'max:250'],
            'subtitle' => ['nullable', 'string', 'max:250'],
            'isbn' => ['nullable', 'string', 'max:20', 'regex:/^[0-9Xx-]{10,17}$/', Rule::unique('books', 'isbn')->ignore($book?->id)],
            'published_year' => ['nullable', 'integer', 'between:1000,'.(now()->year + 1)],
            'pages' => ['nullable', 'integer', 'between:1,20000'],
            'language' => ['required', 'string', 'max:10'],
            'description' => ['nullable', 'string', 'max:10000'],
            'is_featured' => ['boolean'],
            'authors' => ['required', 'array', 'min:1', 'max:5'],
            'authors.*' => ['required', 'string', 'max:120'],
            'publisher' => ['nullable', 'string', 'max:120'],
            'categories' => ['array'],
            'categories.*' => ['integer', 'exists:categories,id'],
            'cover' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048', 'dimensions:min_width=200,min_height=280,max_width=4000,max_height=6000'],
            'initial_copies' => ['nullable', 'integer', 'between:0,50'],
        ]);
    }
}
