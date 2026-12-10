<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Book;
use Illuminate\Http\Response;
use Inertia\Inertia;

class PageController extends Controller
{
    public const PAGES = ['tentang', 'kontak', 'faq', 'bantuan', 'syarat', 'privasi'];

    public function show(string $page)
    {
        abort_unless(in_array($page, self::PAGES, true), 404);

        return Inertia::render('public/page', [
            'page' => $page,
            'rules' => HomeController::rules(),
            'contact' => [
                'email' => config('mail.from.address'),
                'address' => config('library.address'),
                'hours' => config('library.hours'),
            ],
        ]);
    }

    public function sitemap(): Response
    {
        $books = Book::query()->latest('updated_at')->limit(5000)->get(['slug', 'updated_at']);
        $urls = collect([url('/'), route('catalog'), ...array_map(fn ($p) => route('page', $p), self::PAGES)])
            ->map(fn ($u) => "<url><loc>{$u}</loc></url>")
            ->merge($books->map(fn ($b) => '<url><loc>'.route('books.show', $b->slug).'</loc><lastmod>'.$b->updated_at->toDateString().'</lastmod></url>'));

        return response('<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'.$urls->join('').'</urlset>', 200, ['Content-Type' => 'application/xml']);
    }

    public function robots(): Response
    {
        $body = implode("\n", [
            'User-agent: *',
            'Disallow: /admin',
            'Disallow: /akun',
            'Disallow: /settings',
            'Disallow: /baca',
            'Disallow: /api',
            'Sitemap: '.url('/sitemap.xml'),
        ]);

        return response($body."\n", 200, ['Content-Type' => 'text/plain']);
    }
}
