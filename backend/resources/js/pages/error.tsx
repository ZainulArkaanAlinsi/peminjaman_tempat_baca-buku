import { Logo } from '@/components/library/logo';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import { Link } from '@inertiajs/react';

const COPY: Record<number, { title: string; text: string }> = {
    403: { title: 'Anda tidak punya akses', text: 'Halaman ini hanya untuk akun tertentu. Masuk dengan akun yang sesuai atau kembali ke beranda.' },
    404: { title: 'Halaman tidak ditemukan', text: 'Tautan mungkin salah atau bukunya sudah dipindahkan. Coba cari lewat katalog.' },
    429: { title: 'Terlalu banyak permintaan', text: 'Mohon tunggu sebentar, lalu coba lagi.' },
    500: { title: 'Terjadi masalah di server', text: 'Ini bukan salah Anda. Coba muat ulang beberapa saat lagi.' },
    503: { title: 'Sedang dalam pemeliharaan', text: 'Kami sedang memperbarui layanan. Silakan kembali sebentar lagi.' },
};

export default function ErrorPage({ status }: { status: 403 | 404 | 429 | 500 | 503 }) {
    const { title, text } = COPY[status] ?? COPY[500];

    return (
        <div className="grid min-h-dvh place-items-center bg-background px-5 py-10">
            <Seo title={`${status} · ${title}`} noindex />
            <main className="w-full max-w-md text-center">
                <Link href="/" aria-label="Buku Siap Pinjam, beranda" className="inline-block"><Logo /></Link>
                <p className="mt-12 font-serif text-7xl font-semibold text-primary/80 tabular">{status}</p>
                <h1 className="mt-4 font-serif text-3xl font-semibold tracking-tight text-balance">{title}</h1>
                <p className="mt-3 text-muted-foreground text-balance">{text}</p>
                <div className="mt-8 flex flex-wrap justify-center gap-3">
                    <Button asChild className="h-12 rounded-full px-8"><Link href="/">Kembali ke beranda</Link></Button>
                    {status === 404 && <Button asChild variant="secondary" className="h-12 rounded-full px-8"><Link href="/katalog">Buka katalog</Link></Button>}
                    {(status === 429 || status === 500 || status === 503) && (
                        <Button variant="secondary" className="h-12 rounded-full px-8" onClick={() => window.location.reload()}>Muat ulang</Button>
                    )}
                </div>
            </main>
        </div>
    );
}
