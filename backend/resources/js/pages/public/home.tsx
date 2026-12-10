import { Seo } from '@/components/library/seo';
import { BookCard } from '@/components/library/book-card';
import { BookCover } from '@/components/library/book-cover';
import { BookGrid, BookRail, Section } from '@/components/public/section';
import { Button } from '@/components/ui/button';
import PublicLayout from '@/layouts/public-layout';
import { formatNumber } from '@/lib/format';
import type { Book, Category, LibraryRules, SharedData } from '@/types';
import { Link, router, usePage } from '@inertiajs/react';
import { BookCheck, BookMarked, BookOpen, Briefcase, ClipboardCheck, Cpu, Feather, FlaskConical, Globe, Landmark, type LucideIcon, Palette, ScrollText, Search, Store, Users } from 'lucide-react';
import { FormEvent, useState } from 'react';

interface Props {
    featured: { data: Book[] };
    popular: { data: Book[] };
    latest: { data: Book[] };
    readable: { data: Book[] };
    categories: Category[];
    stats: { books: number; copies_available: number; members: number; loans_completed: number };
    rules: LibraryRules;
}

const CATEGORY_ICONS: [RegExp, LucideIcon][] = [
    [/fiksi|novel|sastra|puisi/i, Feather],
    [/sains|ilmu|science|biolog|fisika|kimia/i, FlaskConical],
    [/sejarah|history|politik/i, Landmark],
    [/tekno|komputer|program|data/i, Cpu],
    [/klasik|filsafat|agama/i, ScrollText],
    [/bisnis|ekonomi|manajemen|keuangan/i, Briefcase],
    [/seni|desain|musik/i, Palette],
    [/geografi|travel|budaya|bahasa/i, Globe],
];
const categoryIcon = (c: Category): LucideIcon => CATEGORY_ICONS.find(([re]) => re.test(`${c.slug} ${c.name}`))?.[1] ?? BookMarked;

/** Fanned stack of real catalogue covers. Decorative; the links below carry the navigation. */
function HeroCollage({ books }: { books: Book[] }) {
    const picks = books.slice(0, 5);
    if (picks.length < 3) return null;
    const layout = [
        'left-[2%] top-[14%] w-[34%] -rotate-[9deg]',
        'left-[16%] top-[4%] w-[36%] -rotate-[4deg]',
        'left-[33%] top-[0%] w-[38%] rotate-0 z-10',
        'left-[50%] top-[8%] w-[35%] rotate-[5deg]',
        'left-[62%] top-[18%] w-[32%] rotate-[10deg]',
    ];
    const order = picks.length === 5 ? [1, 2, 0, 3, 4] : picks.map((_, i) => i);
    const slots = picks.length === 5 ? layout : layout.slice(0, picks.length).map((_, i, a) => layout[Math.round((i * 4) / (a.length - 1))]);
    return (
        <div className="relative mx-auto aspect-[5/4] w-full max-w-md lg:max-w-none" aria-hidden>
            <div className="absolute inset-x-[6%] bottom-[4%] h-[14%] rounded-[50%] bg-[color:var(--ink)]/15 blur-2xl" />
            {order.map((bi, slot) => (
                <div key={picks[bi].id} className={`absolute ${slots[slot]} transition-transform duration-500 ease-[var(--ease-spring)] hover:-translate-y-2`}>
                    <BookCover src={picks[bi].cover_url} title={picks[bi].title} author={picks[bi].author} priority className="w-full" />
                </div>
            ))}
        </div>
    );
}

export default function Home({ featured, popular, latest, readable, categories, stats, rules }: Props) {
    const { auth } = usePage<SharedData>().props;
    const [q, setQ] = useState('');

    const search = (e: FormEvent) => {
        e.preventDefault();
        router.get('/katalog', q.trim() ? { q: q.trim() } : {});
    };

    const heroBooks = [...featured.data, ...popular.data, ...latest.data].filter((b, i, all) => all.findIndex((x) => x.id === b.id) === i).slice(0, 5);

    const statItems = [
        { label: 'Judul buku', value: stats.books },
        { label: 'Eksemplar tersedia', value: stats.copies_available },
        { label: 'Anggota', value: stats.members },
        { label: 'Pinjaman selesai', value: stats.loans_completed },
    ];

    const steps = [
        { icon: Search, title: 'Pilih buku', text: 'Cari di katalog dan cek eksemplar yang tersedia.' },
        { icon: ClipboardCheck, title: 'Ajukan pinjaman', text: `Maksimal ${rules.max_active_loans} pinjaman aktif sekaligus.` },
        { icon: Store, title: 'Ambil di perpustakaan', text: `Ambil dalam ${rules.pickup_days} hari setelah disetujui.` },
        { icon: BookCheck, title: 'Kembalikan', text: `Lama pinjam ${rules.loan_days} hari. Ajukan pengembalian dari akun Anda.` },
    ];

    return (
        <PublicLayout>
            <Seo title="Pinjam buku, baca di mana saja" description="Katalog perpustakaan digital dengan peminjaman buku fisik. Cari buku, ajukan pinjaman, ambil di perpustakaan." jsonLd={{ '@context': 'https://schema.org', '@type': 'Library', name: 'Buku Siap Pinjam' }} />

            <div className="paper-bg">
                <section className="mx-auto grid max-w-6xl items-center gap-10 px-5 pt-10 pb-8 sm:px-8 sm:pt-16 sm:pb-12 lg:grid-cols-[1.05fr_1fr] lg:gap-6">
                    <div>
                        <p className="inline-flex items-center gap-2 rounded-full border border-border bg-surface px-3 py-1 text-xs font-medium text-primary">
                            <BookOpen className="size-3.5" aria-hidden />
                            Perpustakaan digital dan peminjaman buku
                        </p>
                        <h1 className="mt-5 max-w-3xl font-serif text-[2.5rem] leading-[1.04] font-bold tracking-tight text-balance sm:text-6xl">Temukan buku berikutnya, pinjam dalam beberapa ketukan.</h1>
                        <p className="mt-5 max-w-xl text-base text-muted-foreground text-balance sm:text-lg">Lihat stok secara langsung, ajukan pinjaman dari ponsel, lalu ambil bukunya di perpustakaan.</p>

                        <form role="search" onSubmit={search} className="mt-8 flex max-w-xl items-center gap-2 rounded-full border border-border/70 bg-surface p-1.5 pl-5 shadow-card focus-within:ring-2 focus-within:ring-ring">
                            <Search className="size-5 shrink-0 text-muted-foreground" aria-hidden />
                            <label htmlFor="hero-q" className="sr-only">Cari judul, penulis, atau ISBN</label>
                            <input id="hero-q" type="search" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Cari judul, penulis, atau ISBN" className="h-11 min-w-0 flex-1 bg-transparent text-base outline-none placeholder:text-muted-foreground" />
                            <Button type="submit" className="h-11 rounded-full px-6">Cari</Button>
                        </form>
                    </div>
                    <HeroCollage books={heroBooks} />
                </section>

                <section className="mx-auto max-w-6xl px-5 pb-10 sm:px-8 sm:pb-14">
                    <dl className="grid grid-cols-2 divide-border/70 rounded-2xl border border-border/70 bg-surface/80 shadow-card sm:grid-cols-4 sm:divide-x">
                        {statItems.map((s, i) => (
                            <div key={s.label} className={`px-5 py-5 sm:px-7 ${i % 2 === 1 ? 'border-l border-border/70 sm:border-l-0' : ''} ${i > 1 ? 'border-t border-border/70 sm:border-t-0' : ''}`}>
                                <dd className="font-serif text-3xl font-semibold tabular sm:text-4xl">{formatNumber(s.value)}</dd>
                                <dt className="mt-1 text-sm text-muted-foreground">{s.label}</dt>
                            </div>
                        ))}
                    </dl>
                </section>
            </div>

            {featured.data.length > 0 && (
                <Section title="Pilihan pustakawan" description="Buku yang layak dibaca lebih dulu." href="/katalog?sort=rating">
                    <BookRail books={featured.data} priority />
                </Section>
            )}

            {popular.data.length > 0 && (
                <Section title="Paling sering dipinjam" href="/katalog?sort=popular">
                    <BookRail books={popular.data} />
                </Section>
            )}

            {latest.data.length > 0 && (
                <Section title="Baru ditambahkan" href="/katalog?sort=newest">
                    <BookGrid books={latest.data.slice(0, 5)} />
                </Section>
            )}

            {categories.length > 0 && (
                <Section title="Jelajahi kategori">
                    <ul className="flex flex-wrap gap-2.5">
                        {categories.map((c) => (
                            <li key={c.slug}>
                                <Link href={`/katalog?category=${encodeURIComponent(c.slug)}`} className="inline-flex min-h-11 items-center gap-2 rounded-full border border-border/70 bg-surface px-4 text-sm font-medium shadow-card transition-colors hover:bg-accent">
                                    {(() => {
                                        const Icon = categoryIcon(c);
                                        return <Icon className="size-4 text-primary" aria-hidden />;
                                    })()}
                                    {c.name}
                                    {c.books_count !== undefined && <span className="text-muted-foreground tabular">{c.books_count}</span>}
                                </Link>
                            </li>
                        ))}
                    </ul>
                </Section>
            )}

            {readable.data.length > 0 && (
                <section className="bg-surface">
                    <Section title="Bisa dibaca online" description="Buka langsung di browser setelah masuk. Tanpa perlu menunggu stok.">
                        <ul className="grid grid-cols-2 gap-x-4 gap-y-8 sm:grid-cols-3 md:grid-cols-6">
                            {readable.data.map((b) => (
                                <li key={b.id}>
                                    <BookCard book={b} />
                                </li>
                            ))}
                        </ul>
                    </Section>
                </section>
            )}

            <Section title="Cara meminjam" description="Empat langkah, tanpa biaya.">
                <ol className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                    {steps.map((s, i) => (
                        <li key={s.title} className="rounded-2xl border border-border/70 bg-surface p-5 shadow-card">
                            <div className="flex items-center justify-between">
                                <span className="grid size-10 place-items-center rounded-xl bg-accent text-accent-foreground">
                                    <s.icon className="size-5" aria-hidden />
                                </span>
                                <span className="font-serif text-2xl text-muted-foreground/60 tabular">{i + 1}</span>
                            </div>
                            <h3 className="mt-4 font-semibold">{s.title}</h3>
                            <p className="mt-1 text-sm text-muted-foreground">{s.text}</p>
                        </li>
                    ))}
                </ol>
                <p className="mt-5 text-sm text-muted-foreground">
                    Butuh penjelasan lengkap? <Link href="/halaman/bantuan" className="font-medium text-primary underline-offset-4 hover:underline">Baca panduan peminjaman</Link>.
                </p>
            </Section>

            <section className="mx-auto max-w-6xl px-5 pb-14 sm:px-8 sm:pb-20">
                <div className="grid gap-8 rounded-3xl border border-border/70 bg-surface p-6 shadow-card sm:p-10 md:grid-cols-[1.2fr_1fr] md:items-center">
                    <div>
                        <h2 className="font-serif text-2xl font-semibold tracking-tight text-balance sm:text-3xl">{auth.user ? 'Lanjutkan membaca dan meminjam.' : 'Buat akun, mulai pinjam hari ini.'}</h2>
                        <p className="mt-2 max-w-md text-sm text-muted-foreground">
                            {auth.user ? 'Pantau status pinjaman dan buku favorit Anda dari satu tempat.' : 'Gratis. Dengan akun, Anda bisa mengajukan pinjaman, menyimpan favorit, dan membaca buku digital.'}
                        </p>
                        <div className="mt-6 flex flex-wrap gap-3">
                            {auth.user ? (
                                <Button asChild className="h-12 rounded-full px-7"><Link href="/akun/peminjaman">Pinjaman saya</Link></Button>
                            ) : (
                                <>
                                    <Button asChild className="h-12 rounded-full px-7"><Link href={route('register')}>Buat akun</Link></Button>
                                    <Button asChild variant="ghost" className="h-12 rounded-full px-5"><Link href={route('login')}>Masuk</Link></Button>
                                </>
                            )}
                        </div>
                    </div>
                    <ul className="space-y-3 text-sm">
                        <li className="flex items-center gap-3"><BookOpen className="size-5 text-primary" aria-hidden /><span>Pinjam hingga <span className="font-semibold tabular">{rules.loan_days}</span> hari</span></li>
                        <li className="flex items-center gap-3"><Users className="size-5 text-primary" aria-hidden /><span>Maksimal <span className="font-semibold tabular">{rules.max_active_loans}</span> pinjaman aktif</span></li>
                        <li className="flex items-center gap-3"><Store className="size-5 text-primary" aria-hidden /><span>Ambil dalam <span className="font-semibold tabular">{rules.pickup_days}</span> hari setelah disetujui</span></li>
                    </ul>
                </div>
            </section>
        </PublicLayout>
    );
}
