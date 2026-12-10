<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Author;
use App\Models\Category;
use App\Models\Publisher;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Inertia\Inertia;
use Inertia\Response;

/** Categories, authors and publishers share the same simple list + dialog CRUD. */
class TaxonomyController extends Controller
{
    private const TYPES = [
        'kategori' => [Category::class, 'Kategori', true],
        'penulis' => [Author::class, 'Penulis', false],
        'penerbit' => [Publisher::class, 'Penerbit', false],
    ];

    public function index(Request $request, string $type): Response
    {
        [$model, $title, $hasDescription] = $this->type($type);
        $q = trim((string) $request->query('q', ''));
        $query = $model::query()->withCount('books')->orderBy('name');
        if ($q !== '') {
            $query->whereRaw('lower(name) like ?', ['%'.mb_strtolower($q).'%']);
        }

        return Inertia::render('admin/taxonomy', [
            'type' => $type,
            'title' => $title,
            'hasDescription' => $hasDescription,
            'items' => $query->paginate(50)->withQueryString()->through(fn ($m) => [
                'id' => $m->id, 'name' => $m->name, 'slug' => $m->slug,
                'description' => $m->description ?? $m->bio ?? null, 'books_count' => $m->books_count,
            ]),
            'filters' => ['q' => $q],
        ]);
    }

    public function store(Request $request, string $type): RedirectResponse
    {
        [$model, $title] = $this->type($type);
        $data = $this->validated($request, $model);
        $item = $model::create($this->attributes($model, $data));
        AuditLog::record("{$type}.created", $item, ['name' => $item->name]);

        return back()->with('success', "{$title} \"{$item->name}\" ditambahkan.");
    }

    public function update(Request $request, string $type, int $id): RedirectResponse
    {
        [$model, $title] = $this->type($type);
        $item = $model::findOrFail($id);
        $data = $this->validated($request, $model, $item);
        $item->update($this->attributes($model, $data));
        AuditLog::record("{$type}.updated", $item, ['name' => $item->name]);

        return back()->with('success', "{$title} diperbarui.");
    }

    public function destroy(string $type, int $id): RedirectResponse
    {
        [$model, $title] = $this->type($type);
        $item = $model::withCount('books')->findOrFail($id);
        if ($item->books_count > 0) {
            return back()->with('error', "{$title} masih dipakai {$item->books_count} buku. Pindahkan bukunya dulu.");
        }
        $item->delete();
        AuditLog::record("{$type}.deleted", null, ['name' => $item->name]);

        return back()->with('success', "{$title} dihapus.");
    }

    /** @return array{0: class-string<Model>, 1: string, 2: bool} */
    private function type(string $type): array
    {
        abort_unless(isset(self::TYPES[$type]), 404);

        return self::TYPES[$type];
    }

    private function validated(Request $request, string $model, ?Model $item = null): array
    {
        $table = (new $model)->getTable();

        return $request->validate([
            'name' => ['required', 'string', 'max:120', function ($attr, $value, $fail) use ($table, $item) {
                $exists = \DB::table($table)->where('slug', Str::slug($value))->when($item, fn ($q) => $q->where('id', '!=', $item->id))->exists();
                if ($exists) {
                    $fail('Nama ini sudah ada.');
                }
            }],
            'description' => ['nullable', 'string', 'max:500'],
        ]);
    }

    private function attributes(string $model, array $data): array
    {
        $attrs = ['name' => $data['name'], 'slug' => Str::slug($data['name'])];
        if ($model === Category::class) {
            $attrs['description'] = $data['description'] ?? null;
        }
        if ($model === Author::class) {
            $attrs['bio'] = $data['description'] ?? null;
        }

        return $attrs;
    }
}
