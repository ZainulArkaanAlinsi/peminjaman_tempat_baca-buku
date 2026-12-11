import { Availability } from '@/components/library/book-card';
import { BookCover } from '@/components/library/book-cover';
import { Chip, InfoCard, SearchField } from '@/components/library/kit';
import { RatingStars } from '@/components/library/rating-stars';
import { Seo } from '@/components/library/seo';
import { BookRail, Section, SectionHeader } from '@/components/public/section';
import { Button } from '@/components/ui/button';
import PublicLayout from '@/layouts/public-layout';
import { formatDate, formatNumber } from '@/lib/format';
import type { Book, Category, LibraryRules, SharedData } from '@/types';
import { Link, router, usePage } from '@inertiajs/react';
import { AlertTriangle, ArrowRight, BookCheck, BookMarked, BookOpenText, ClipboardCheck, Compass, Heart, Store } from 'lucide-react';
import { FormEvent, useState } from 'react';

interface Member {
    active_loans: number;
    overdue: number;
    next_due_at: string | null;
    reading: { slug: string; title: string; cover_url: string | null; percent: number; chapter: number } | null;
}

interface Props {
    featured: { data: Book[] };
    popular: { data: Book[] };
    latest: { data: Book[] };
    readable: { data: Book[] };
    categories: Category[];
    stats: { books: number; copies_available: number; members: number; loans_completed: number };
    rules: LibraryRules;
    member: Member | null;
}

/** Featured book: large cover with two real covers layered behind it, then title, meta and the call to action. */
function FeaturedHero({ book, label, behind }: { book: Book; label: string; behind: Book[] }) {
    const text = book.excerpt || book.description || '';
    return (
        <article className="fade-up relative isolate overflow-hidden rounded-3xl bg-accent p-4 sm:p-6 lg:p-8" aria-labelledby="hero-title">
            <div aria-hidden className="pointer-events-none absolute -top-16 -right-16 -z-10 size-56 rounded-full bg-sage/20 blur-2xl" />
            <div className="flex gap-5 sm:gap-8">
                <Link href={route('books.show', book.slug)} className="relative block w-[112px] shrink-0 sm:w-[160px] lg:w-[190px]" aria-label={`Buka ${book.title}`}>
                    {behind[0] && <BookCover src={behind[0].cover_url} title={behind[0].title} author={behind[0].author} className="absolute top-2 -left-2 w-full -rotate-[5deg] scale-[0.94] opacity-75" />}
                    {behind[1] && <BookCover src={behind[1].cover_url} title={behind[1].title} author={behind[1].author} className="absolute top-1 left-2 w-full rotate-[4deg] scale-[0.94] opacity-75" />}
                    <BookCover src={book.cover_url} title={book.title} author={book.author} priority className="relative w-full -rotate-1" />
                </Link>
                <div className="min-w-0 flex-1 text-accent-foreground">
                    <p className="eyebrow text-accent-foreground/80">{label}</p>
                    <h2 id="hero-title" className="mt-1.5 line-clamp-4 font-serif text-[22px] leading-[27px] font-semibold text-balance sm:text-[30px] sm:leading-9">
                        {book.title}
                    </h2>
                    {book.author && <p className="mt-1.5 line-clamp-1 text-sm text-accent-foreground/80">{book.author}</p>}
                    <div className="mt-2.5 flex flex-wrap items-center gap-x-3 gap-y-1.5">
                        <RatingStars value={book.rating} count={book.rating_count} compact />
                        <Availability book={book} className="bg-surface" />
                    </div>
                    {text && <p className="mt-3 line-clamp-3 hidden text-sm text-accent-foreground/85 sm:block">{text}</p>}
                    <Button asChild className="mt-4 hidden sm:inline-flex sm:h-12 sm:px-7">
                        <Link href={route('books.show', book.slug)}>
                            Lihat buku <ArrowRight aria-hidden />
                        </Link>
                    </Button>
                </div>
            </div>
            <Button asChild className="mt-4 h-12 w-full sm:hidden">
                <Link href={route('books.show', book.slug)}>
                    Lihat buku <ArrowRight aria-hidden />
                </Link>
            </Button>
        </article>
    );
}

/** Real member context only: active loans and reading progress from the API. Hidden when there is nothing. */
function MemberStrip({ member }: { member: Member }) {
    const items: React.ReactNode[] = [];
    if (member.active_loans > 0) {
        items.push(
            <Link key="loans" href="/akun/peminjaman" className="press flex min-h-14 items-center gap-3 rounded-2xl bg-surface p-3 pr-4 shadow-card">
                <span className={`grid size-10 shrink-0 place-items-center rounded-full ${member.overdue > 0 ? 'bg-destructive/12 text-destructive' : 'bg-accent text-accent-foreground'}`}>
                    {member.overdue > 0 ? <AlertTriangle className="size-5" aria-hidden /> : <BookMarked className="size-5" aria-hidden />}
                </span>
                <span className="min-w-0 flex-1 text-sm">
                    <span className="block font-semibold tabular">{member.active_loans} pinjaman aktif</span>
                    <span className={`block truncate text-xs ${member.overdue > 0 ? 'font-semibold text-destructive' : 'text-muted-foreground'}`}>
                        {member.overdue > 0 ? `${member.overdue} terlambat, segera kembalikan` : member.next_due_at ? `Jatuh tempo terdekat ${formatDate(member.next_due_at)}` : 'Lihat statusnya'}
                    </span>
                </span>
                <ArrowRight className="size-4 shrink-0 text-muted-foreground" aria-hidden />
            </Link>,
        );
    }
    if (member.reading) {
        const r = member.reading;
        items.push(
            <Link key="reading" href={route('reader.show', [r.slug, r.chapter])} className="press flex min-h-14 items-center gap-3 rounded-2xl bg-surface p-3 pr-4 shadow-card">
                <BookCover src={r.cover_url} title={r.title} className="w-10 shrink-0" />
                <span className="min-w-0 flex-1 text-sm">
                    <span className="block text-xs text-muted-foreground">Lanjutkan membaca</span>
                    <span className="block truncate font-semibold">{r.title}</span>
                    <span className="mt-1.5 block h-1 overflow-hidden rounded-full bg-secondary" role="progressbar" aria-valuenow={r.percent} aria-valuemin={0} aria-valuemax={100} aria-label={`Progres membaca ${r.title}`}>
                        <span className="block h-full rounded-full bg-primary" style={{ width: `${r.percent}%` }} />
                    </span>
                </span>
                <span className="text-xs font-semibold text-muted-foreground tabular">{r.percent}%</span>
            </Link>,
        );
    }
    if (items.length === 0) return null;
    return <div className={`grid gap-3 ${items.length > 1 ? 'sm:grid-cols-2' : ''}`}>{items}</div>;
}

export default function Home({ featured, popular, latest, readable, categories, stats, rules, member }: Props) {
    const { auth } = usePage<SharedData>().props;
    const [q, setQ] = useState('');
    const first = auth.user?.name.split(' ')[0];

    const search = (e: FormEvent) => {
        e.preventDefault();
        router.get('/katalog', q.trim() ? { q: q.trim() } : {});
    };

    const pool = [...featured.data, ...popular.data, ...latest.data].filter((b, i, all) => all.findIndex((x) => x.id === b.id) === i);
    const hero = featured.data[0] ?? popular.data[0] ?? latest.data[0] ?? null;
    const heroLabel = featured.data[0] ? 'Pilihan pustakawan' : popular.data[0] ? 'Buku populer' : 'Buku terbaru';
    const behind = pool.filter((b) => b.id !== hero?.id).slice(0, 2);

    const quick = [
        { label: 'Katalog', href: '/katalog', icon: Compass },
        { label: 'Favorit', href: '/akun/favorit', icon: Heart },
        { label: 'Pinjaman', href: '/akun/peminjaman', icon: BookMarked },
        ...(readable.data.length > 0 ? [{ label: 'Baca online', href: '#baca-online', icon: BookOpenText }] : []),
    ];

    const steps = [
        { icon: Compass, title: 'Pilih buku', text: 'Cari di katalog dan cek eksemplar yang tersedia.' },
        { icon: ClipboardCheck, title: 'Ajukan pinjaman', text: `Maksimal ${rules.max_active_loans} pinjaman aktif sekaligus.` },
        { icon: Store, title: 'Ambil di perpustakaan', text: `Ambil dalam ${rules.pickup_days} hari setelah disetujui.` },
        { icon: BookCheck, title: 'Kembalikan', text: `Lama pinjam ${rules.loan_days} hari. Ajukan pengembalian dari akun Anda.` },
    ];

    return (
        <PublicLayout greeting={first}>
            <Seo title="Pinjam buku, baca di mana saja" description="Katalog perpustakaan digital dengan peminjaman buku fisik. Cari buku, ajukan pinjaman, ambil di perpustakaan." jsonLd={{ '@context': 'https://schema.org', '@type': 'Library', name: 'Buku Siap Pinjam' }} />

            <section className="mx-auto grid max-w-6xl gap-4 px-5 pt-4 pb-2 sm:px-8 sm:pt-8 lg:grid-cols-[1fr_1.05fr] lg:items-center lg:gap-12 lg:pt-14">
                <div className="order-2 space-y-4 lg:order-1 lg:space-y-6">
                    <div>
                        <p className="eyebrow hidden text-primary lg:block">Perpustakaan digital dan peminjaman buku</p>
                        <h1 className="sr-only font-serif lg:not-sr-only lg:mt-3 lg:text-[44px] lg:leading-[1.08] lg:font-semibold lg:text-balance">Temukan buku berikutnya, pinjam dalam beberapa ketukan.</h1>
                        <p className="mt-4 hidden max-w-md text-muted-foreground lg:block lg:text-lg">Lihat stok secara langsung, ajukan pinjaman dari ponsel, lalu ambil bukunya di perpustakaan.</p>
                    </div>
                    <SearchField id="hero-q" value={q} onChange={setQ} onSubmit={search} onClear={() => setQ('')} className="lg:max-w-lg" />
                    {member && <MemberStrip member={member} />}
                    <ul className="grid grid-cols-4 gap-2 lg:max-w-lg" aria-label="Pintasan">
                        {quick.map(({ label, href, icon: Icon }) => (
                            <li key={label}>
                                {href.startsWith('#') ? (
                                    <a href={href} className="press flex h-full min-h-[76px] flex-col items-center justify-center gap-1.5 rounded-2xl bg-surface px-1 py-2.5 text-center text-xs font-semibold shadow-card">
                                        <span className="grid size-9 place-items-center rounded-full bg-accent text-accent-foreground"><Icon className="size-[18px]" aria-hidden /></span>
                                        {label}
                                    </a>
                                ) : (
                                    <Link href={href} className="press flex h-full min-h-[76px] flex-col items-center justify-center gap-1.5 rounded-2xl bg-surface px-1 py-2.5 text-center text-xs font-semibold shadow-card">
                                        <span className="grid size-9 place-items-center rounded-full bg-accent text-accent-foreground"><Icon className="size-[18px]" aria-hidden /></span>
                                        {label}
                                    </Link>
                                )}
                            </li>
                        ))}
                    </ul>
                </div>
                {hero && (
                    <div className="order-1 lg:order-2">
                        <FeaturedHero book={hero} label={heroLabel} behind={behind} />
                    </div>
                )}
            </section>

            {categories.length > 0 && (
                <section className="mx-auto max-w-6xl py-4 sm:px-8 sm:py-6" aria-label="Kategori">
                    <ul className="scrollbar-none flex gap-2 overflow-x-auto px-5 py-1 sm:px-0">
                        <li className="shrink-0"><Chip href="/katalog" active>Semua</Chip></li>
                        {categories.map((c) => (
                            <li key={c.slug} className="shrink-0">
                                <Chip href={`/katalog?category=${encodeURIComponent(c.slug)}`}>
                                    {c.name}
                                    {c.books_count !== undefined && <span className="text-xs font-medium text-muted-foreground tabular">{c.books_count}</span>}
                                </Chip>
                            </li>
                        ))}
                    </ul>
                </section>
            )}

            {featured.data.length > 1 && (
                <Section title="Pilihan pustakawan" description="Buku yang layak dibaca lebih dulu." href="/katalog?sort=rating">
                    <BookRail books={featured.data} />
                </Section>
            )}

            {popular.data.length > 0 && (
                <Section title="Buku populer" description="Paling sering dipinjam anggota." href="/katalog?sort=popular">
                    <BookRail books={popular.data} />
                </Section>
            )}

            {latest.data.length > 0 && (
                <Section title="Buku terbaru" href="/katalog?sort=newest">
                    <BookRail books={latest.data} />
                </Section>
            )}

            {readable.data.length > 0 && (
                <section id="baca-online" className="my-4 scroll-mt-20 bg-accent/60 py-2 dark:bg-surface">
                    <Section title="Bisa dibaca online" description="Buka langsung di browser setelah masuk. Tanpa menunggu stok.">
                        <BookRail books={readable.data} />
                    </Section>
                </section>
            )}

            <section className="mx-auto max-w-6xl px-5 py-4 sm:px-8 sm:py-8">
                <SectionHeader title="Cara meminjam" description={`Empat langkah, tanpa biaya. ${formatNumber(stats.books)} judul dan ${formatNumber(stats.copies_available)} eksemplar siap dipinjam.`} />
                <ol className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                    {steps.map((s, i) => (
                        <li key={s.title} className="flex gap-3 rounded-2xl bg-surface p-4 shadow-card sm:block">
                            <span className="grid size-10 shrink-0 place-items-center rounded-full bg-accent text-accent-foreground">
                                <s.icon className="size-5" aria-hidden />
                            </span>
                            <div className="sm:mt-3">
                                <h3 className="font-semibold">
                                    <span className="text-muted-foreground tabular">{i + 1}. </span>
                                    {s.title}
                                </h3>
                                <p className="mt-0.5 text-sm text-muted-foreground">{s.text}</p>
                            </div>
                        </li>
                    ))}
                </ol>
                <p className="mt-4 text-sm text-muted-foreground">
                    Butuh penjelasan lengkap? <Link href="/halaman/bantuan" className="inline-flex min-h-11 items-center font-semibold text-primary underline-offset-4 hover:underline">Baca panduan peminjaman</Link>
                </p>
            </section>

            {!auth.user && (
                <section className="mx-auto max-w-6xl px-5 pt-2 sm:px-8">
                    <InfoCard tone="tint" className="grid gap-5 p-6 sm:p-10 md:grid-cols-[1.2fr_1fr] md:items-center">
                        <div>
                            <h2 className="font-serif text-[21px] leading-[26px] font-semibold text-balance sm:text-3xl">Buat akun, mulai pinjam hari ini.</h2>
                            <p className="mt-2 max-w-md text-sm text-accent-foreground/85">Gratis. Dengan akun, Anda bisa mengajukan pinjaman, menyimpan favorit, dan membaca buku digital.</p>
                            <div className="mt-5 flex flex-wrap gap-3">
                                <Button asChild className="h-12 px-7"><Link href={route('register')}>Buat akun</Link></Button>
                                <Button asChild variant="ghost" className="h-12 px-5"><Link href={route('login')}>Masuk</Link></Button>
                            </div>
                        </div>
                        <ul className="space-y-1 text-sm">
                            <li className="flex min-h-11 items-center gap-3"><BookCheck className="size-5 text-primary" aria-hidden /><span>Pinjam hingga <span className="font-semibold tabular">{rules.loan_days}</span> hari</span></li>
                            <li className="flex min-h-11 items-center gap-3"><ClipboardCheck className="size-5 text-primary" aria-hidden /><span>Maksimal <span className="font-semibold tabular">{rules.max_active_loans}</span> pinjaman aktif</span></li>
                            <li className="flex min-h-11 items-center gap-3"><Store className="size-5 text-primary" aria-hidden /><span>Ambil dalam <span className="font-semibold tabular">{rules.pickup_days}</span> hari setelah disetujui</span></li>
                        </ul>
                    </InfoCard>
                </section>
            )}
        </PublicLayout>
    );
}
