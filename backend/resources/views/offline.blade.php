<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <title>Sedang offline · {{ config('app.name') }}</title>
    <style>
        :root { color-scheme: light dark; --bg:#f6f2e9; --fg:#1c1b19; --muted:#5f5a50; --primary:#2f5d46; }
        @media (prefers-color-scheme: dark) { :root { --bg:#111311; --fg:#ede9e0; --muted:#a9a397; --primary:#86bf9f; } }
        body { margin:0; min-height:100vh; display:grid; place-items:center; background:var(--bg); color:var(--fg);
               font: 16px/1.5 'Instrument Sans', ui-sans-serif, system-ui, sans-serif; padding: 24px; }
        main { max-width: 420px; text-align:center; }
        h1 { font: 600 28px/1.2 'Fraunces', Georgia, serif; margin: 16px 0 8px; }
        p { color: var(--muted); margin: 0 0 24px; }
        button { min-height:44px; padding:0 20px; border:0; border-radius:999px; background:var(--primary); color:var(--bg); font:inherit; font-weight:600; cursor:pointer; }
    </style>
</head>
<body>
<main>
    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M12 6.5C10 5 7 4.5 4 5v13c3-.5 6 0 8 1.5 2-1.5 5-2 8-1.5V5c-3-.5-6 0-8 1.5Z"/><path d="M12 6.5V19.5"/></svg>
    <h1>Kamu sedang offline</h1>
    <p>Katalog dan peminjaman butuh koneksi internet. Halaman yang pernah kamu buka mungkin masih bisa dilihat.</p>
    <button onclick="location.reload()">Coba lagi</button>
</main>
</body>
</html>
