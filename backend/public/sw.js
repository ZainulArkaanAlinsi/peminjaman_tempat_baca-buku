/*
 * Buku Siap Pinjam service worker.
 * - Precaches the offline page and icons.
 * - Cache-first for hashed build assets (/build/*) and fonts/covers (immutable or public).
 * - Network-first for public HTML pages, falling back to cache, then to /offline.
 * - Never caches: non-GET requests, /api/*, /akun/*, /admin/*, /settings/*, /baca/*, auth pages,
 *   Inertia JSON responses, or anything sent with credentials-specific data.
 */
const VERSION = 'v1';
const STATIC_CACHE = `bsp-static-${VERSION}`;
const PAGE_CACHE = `bsp-pages-${VERSION}`;
const PRECACHE = ['/offline', '/icons/icon-192.png', '/icons/icon-512.png', '/icons/icon.svg', '/manifest.webmanifest'];
const PRIVATE = [/^\/api\//, /^\/akun/, /^\/admin/, /^\/settings/, /^\/baca\//, /^\/login/, /^\/register/, /^\/logout/, /^\/forgot-password/, /^\/reset-password/, /^\/verify-email/, /^\/internal\//];

self.addEventListener('install', (event) => {
    event.waitUntil(caches.open(STATIC_CACHE).then((c) => c.addAll(PRECACHE)));
});

self.addEventListener('activate', (event) => {
    event.waitUntil(
        caches.keys().then((keys) => Promise.all(keys.filter((k) => ![STATIC_CACHE, PAGE_CACHE].includes(k)).map((k) => caches.delete(k)))).then(() => self.clients.claim()),
    );
});

self.addEventListener('message', (event) => {
    if (event.data === 'SKIP_WAITING') self.skipWaiting();
});

self.addEventListener('fetch', (event) => {
    const req = event.request;
    if (req.method !== 'GET') return;
    const url = new URL(req.url);

    // Cross-origin: fonts and Open Library covers are public; cache them opportunistically.
    if (url.origin !== self.location.origin) {
        if (url.hostname.endsWith('fonts.bunny.net') || url.hostname === 'covers.openlibrary.org') {
            event.respondWith(cacheFirst(req, STATIC_CACHE));
        }
        return;
    }

    if (PRIVATE.some((re) => re.test(url.pathname))) return;
    if (req.headers.get('X-Inertia')) return; // JSON page props may be personalised

    if (url.pathname.startsWith('/build/') || url.pathname.startsWith('/icons/') || url.pathname.startsWith('/storage/covers/')) {
        event.respondWith(cacheFirst(req, STATIC_CACHE));
        return;
    }

    if (req.mode === 'navigate') {
        event.respondWith(networkFirstPage(req));
    }
});

async function cacheFirst(req, cacheName) {
    const cached = await caches.match(req);
    if (cached) return cached;
    try {
        const res = await fetch(req);
        if (res.ok || res.type === 'opaque') (await caches.open(cacheName)).put(req, res.clone());
        return res;
    } catch {
        return cached || Response.error();
    }
}

async function networkFirstPage(req) {
    try {
        const res = await fetch(req);
        // Only cache public pages rendered for guests (the server marks personalised pages private).
        const cc = res.headers.get('Cache-Control') || '';
        if (res.ok && !cc.includes('private') && !cc.includes('no-store')) {
            (await caches.open(PAGE_CACHE)).put(req, res.clone());
        }
        return res;
    } catch {
        return (await caches.match(req)) || (await caches.match('/offline'));
    }
}
