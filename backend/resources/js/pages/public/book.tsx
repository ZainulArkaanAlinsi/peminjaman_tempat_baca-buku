import { BookCover } from '@/components/library/book-cover';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { RatingInput, RatingStars } from '@/components/library/rating-stars';
import { Seo } from '@/components/library/seo';
import { BookRail, Section } from '@/components/public/section';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Label } from '@/components/ui/label';
import PublicLayout from '@/layouts/public-layout';
import { formatDate, formatNumber } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { Book, Loan, LibraryRules, Review, SharedData } from '@/types';
import { Link, router, useForm, usePage } from '@inertiajs/react';
import { BookOpenText, CalendarClock, ChevronLeft, Check, Clock, Heart, LoaderCircle, LogIn, PackageX, Trash2 } from 'lucide-react';
import { FormEvent, useEffect, useState } from 'react';

interface Props {
    book: Book;
    reviews: { data: Review[] };
    myReview: { id: number; rating: number; body: string | null } | null;
    related: { data: Book[] };
    activeLoan: Loan | null;
    canReview: boolean;
    rules: LibraryRules;
}

const LANGUAGES: Record<string, string> = { id: 'Indonesia', en: 'Inggris', ar: 'Arab', jv: 'Jawa', ms: 'Melayu' };

export default function BookPage({ book, reviews, myReview, related, activeLoan, canReview, rules }: Props) {
    const { auth } = usePage<SharedData>().props;
    const [confirmOpen, setConfirmOpen] = useState(false);
    const [borrowing, setBorrowing] = useState(false);
    const [expanded, setExpanded] = useState(false);
    const [favBusy, setFavBusy] = useState(false);

    const outOfStock = book.is_available === false;

    // Tell fixed siblings (install banner) how tall the sticky borrow bar is, so nothing sits under it.
    useEffect(() => {
        const mq = window.matchMedia('(max-width: 767px)');
        const apply = () => document.documentElement.style.setProperty('--sticky-h', mq.matches ? '72px' : '0px');
        apply();
        mq.addEventListener('change', apply);
        return () => {
            mq.removeEventListener('change', apply);
            document.documentElement.style.removeProperty('--sticky-h');
        };
    }, []);
    const description = book.description ?? '';
    const longDescription = description.length > 320;

    const borrow = () => {
        setBorrowing(true);
        router.post(route('books.borrow', book.slug), {}, {
            preserveScroll: true,
            onSuccess: () => setConfirmOpen(false),
            onFinish: () => setBorrowing(false),
        });
    };

    const toggleFavorite = () => {
        setFavBusy(true);
        router.post(route('books.favorite', book.slug), {}, { preserveScroll: true, onFinish: () => setFavBusy(false) });
    };

    const meta: [string, string | null | undefined][] = [
        ['Penerbit', book.publisher],
        ['ISBN', book.isbn],
        ['Tahun terbit', book.published_year ? String(book.published_year) : null],
        ['Halaman', book.pages ? formatNumber(book.pages) : null],
        ['Bahasa', LANGUAGES[book.language] ?? book.language],
        ['Kategori', book.categories?.map((c) => c.name).join(', ')],
    ];

    const jsonLd: Record<string, unknown> = {
        '@context': 'https://schema.org',
        '@type': 'Book',
        name: book.title,
        ...(book.authors?.length ? { author: book.authors.map((a) => ({ '@type': 'Person', name: a.name })) } : {}),
        ...(book.isbn ? { isbn: book.isbn } : {}),
        ...(book.published_year ? { datePublished: String(book.published_year) } : {}),
        ...(book.cover_url ? { image: book.cover_url } : {}),
        ...(book.rating !== null && book.rating_count > 0 ? { aggregateRating: { '@type': 'AggregateRating', ratingValue: book.rating, reviewCount: book.rating_count } } : {}),
    };

    /** Primary borrowing action; rendered in the page and in the mobile sticky bar. */
    const primaryAction = (compact: boolean) => {
        const btn = cn('h-12 text-base', compact ? 'flex-1' : 'w-full sm:w-auto sm:px-10');
        if (!auth.user) {
            return (
                <Button asChild className={btn}>
                    <Link href={route('login')}><LogIn aria-hidden />{compact ? 'Masuk & pinjam' : 'Masuk untuk meminjam'}</Link>
                </Button>
            );
        }
        if (activeLoan) {
            return (
                <Button asChild variant="secondary" className={btn}>
                    <Link href="/akun/peminjaman">{compact ? 'Lihat pinjaman' : 'Lihat pinjaman saya'}</Link>
                </Button>
            );
        }
        if (outOfStock) {
            return <Button disabled className={btn}><PackageX aria-hidden />Stok habis</Button>;
        }
        return <Button onClick={() => setConfirmOpen(true)} className={btn}>Pinjam buku</Button>;
    };

    /** Availability, loan status and actions. Primary borrow action is in the sticky bar on phones. */
    const BorrowPanel = ({ mobile }: { mobile?: boolean }) => (
        <div>
            {book.copies_total !== null && book.copies_available !== null && (
                <p className={cn('inline-flex items-center gap-1.5 text-sm font-semibold', outOfStock ? 'text-warning' : 'text-success')}>
                    {outOfStock ? <Clock className="size-4" aria-hidden /> : <Check className="size-4" strokeWidth={3} aria-hidden />}
                    <span className="tabular">{book.copies_available}</span> dari <span className="tabular">{book.copies_total}</span> eksemplar tersedia
                </p>
            )}

            {activeLoan ? (
                <div className="mt-3 space-y-2">
                    <div className="flex flex-wrap items-center gap-2">
                        <LoanStatusBadge status={activeLoan.status} label={activeLoan.status_label} />
                        {activeLoan.due_at && (
                            <span className="inline-flex items-center gap-1.5 text-sm text-muted-foreground">
                                <CalendarClock className="size-4" aria-hidden />
                                Jatuh tempo <span className="tabular">{formatDate(activeLoan.due_at)}</span>
                            </span>
                        )}
                    </div>
                    <p className="text-sm text-muted-foreground">Anda sudah memiliki pinjaman aktif untuk buku ini.</p>
                </div>
            ) : outOfStock ? (
                <p className="mt-2 text-sm text-muted-foreground">Semua eksemplar sedang dipinjam. Coba lagi beberapa hari lagi atau lihat buku serupa di bawah.</p>
            ) : (
                <p className="mt-2 text-sm text-muted-foreground">Pinjam <span className="tabular">{rules.loan_days}</span> hari. Setelah disetujui, ambil di perpustakaan dalam <span className="tabular">{rules.pickup_days}</span> hari.</p>
            )}

            <div className="mt-4 flex flex-wrap items-center gap-3">
                {!mobile && <div className="w-full sm:w-auto">{primaryAction(false)}</div>}
                {book.has_digital && (
                    <Button asChild variant="outline" className="h-12 flex-1 px-6 md:flex-none">
                        <Link href={auth.user ? route('reader.show', book.slug) : route('login')}>
                            <BookOpenText aria-hidden />
                            {auth.user ? 'Baca online' : 'Masuk untuk baca online'}
                        </Link>
                    </Button>
                )}
                {auth.user && (
                    <Button variant="ghost" onClick={toggleFavorite} disabled={favBusy} aria-pressed={!!book.is_favorite} className="h-12 flex-1 px-5 md:flex-none">
                        <Heart className={cn(book.is_favorite && 'fill-destructive text-destructive')} aria-hidden />
                        {book.is_favorite ? 'Tersimpan' : 'Simpan ke favorit'}
                    </Button>
                )}
            </div>
        </div>
    );

    return (
        <PublicLayout>
            <Seo title={book.title} description={book.excerpt || `Pinjam ${book.title}${book.author ? ` oleh ${book.author}` : ''} di Buku Siap Pinjam.`} image={book.cover_url} type="book" jsonLd={jsonLd} />

            <article className="pb-4">
                <div className="bg-accent/70 pt-3 pb-8 md:bg-transparent md:pt-8 md:pb-0 dark:bg-surface md:dark:bg-transparent">
                    <div className="mx-auto max-w-6xl px-5 sm:px-8">
                        <nav aria-label="Navigasi" className="mb-3 md:mb-6">
                            <Link href="/katalog" className="-ml-2 inline-flex min-h-11 items-center gap-0.5 rounded-full pr-3 pl-1 text-sm font-semibold text-primary hover:bg-accent">
                                <ChevronLeft className="size-5" aria-hidden />
                                Katalog
                            </Link>
                        </nav>

                        <div className="grid gap-6 md:grid-cols-[260px_minmax(0,1fr)] md:gap-12 lg:grid-cols-[300px_minmax(0,1fr)]">
                            <div className="fade-up mx-auto w-44 min-[400px]:w-48 md:sticky md:top-24 md:mx-0 md:w-full md:self-start">
                                <BookCover src={book.cover_url} title={book.title} author={book.author} priority className="w-full" />
                            </div>

                            <div className="min-w-0">
                                <div className="text-center md:text-left">
                                    {book.category && <p className="eyebrow text-primary">{book.category}</p>}
                                    <h1 className="mt-2 font-serif text-[28px] leading-[34px] font-semibold text-balance sm:text-5xl sm:leading-[1.08]">{book.title}</h1>
                                    {book.subtitle && <p className="mt-2 text-base text-muted-foreground">{book.subtitle}</p>}
                                    {book.authors && book.authors.length > 0 && <p className="mt-2 text-base">oleh <span className="font-semibold">{book.authors.map((a) => a.name).join(', ')}</span></p>}
                                    <div className="mt-3 flex justify-center md:justify-start"><RatingStars value={book.rating} count={book.rating_count} size="md" /></div>
                                </div>

                                <div className="mt-5 hidden rounded-2xl bg-surface p-5 shadow-card md:block">
                                    {BorrowPanel({})}
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div className="mx-auto max-w-6xl px-5 sm:px-8">
                    <div className="-mt-5 rounded-2xl bg-surface p-4 shadow-card md:hidden">
                        {BorrowPanel({ mobile: true })}
                    </div>

                    <div className="md:grid md:grid-cols-[260px_minmax(0,1fr)] md:gap-12 lg:grid-cols-[300px_minmax(0,1fr)]">
                        <div className="hidden md:block" aria-hidden />
                        <div className="min-w-0">
                            {description && (
                                <div className="mt-8">
                                    <h2 className="font-serif text-[21px] leading-[26px] font-semibold">Tentang buku ini</h2>
                                    <p className={cn('mt-2 text-[15px] leading-relaxed whitespace-pre-line text-foreground/90', !expanded && longDescription && 'line-clamp-5')}>{description}</p>
                                    {longDescription && (
                                        <button type="button" onClick={() => setExpanded((v) => !v)} aria-expanded={expanded} className="mt-1 inline-flex min-h-11 items-center text-sm font-semibold text-primary">
                                            {expanded ? 'Tampilkan lebih sedikit' : 'Selengkapnya'}
                                        </button>
                                    )}
                                </div>
                            )}

                            <dl className="mt-6 rounded-2xl bg-surface px-4 text-[15px] shadow-card md:text-sm">
                                {meta.filter(([, v]) => v).map(([k, v]) => (
                                    <div key={k} className="flex justify-between gap-6 border-b border-border py-3 last:border-b-0">
                                        <dt className="text-muted-foreground">{k}</dt>
                                        <dd className="min-w-0 text-right font-medium break-words tabular">{v}</dd>
                                    </div>
                                ))}
                            </dl>
                        </div>
                    </div>

                <ReviewsBlock slug={book.slug} reviews={reviews.data} myReview={myReview} canReview={canReview} ratingCount={book.rating_count} />
                </div>
            </article>

            {related.data.length > 0 && (
                <Section title="Buku serupa">
                    <BookRail books={related.data} />
                </Section>
            )}

            <div className="bg-background hairline-t fixed inset-x-0 bottom-[var(--nav-h)] z-30 h-[72px] px-4 py-3 md:hidden">
                <div className="mx-auto flex h-full max-w-md items-center gap-3">
                    <div className="min-w-0 flex-1 text-xs leading-4">
                        <p className="truncate font-semibold">{book.title}</p>
                        {book.copies_available !== null && (
                            <p className={cn('inline-flex items-center gap-1 font-semibold tabular', outOfStock ? 'text-warning' : 'text-success')}>
                                {outOfStock ? <Clock className="size-3" aria-hidden /> : <Check className="size-3" strokeWidth={3} aria-hidden />}
                                {outOfStock ? 'Sedang dipinjam' : `${book.copies_available} tersedia`}
                            </p>
                        )}
                    </div>
                    <div className="flex max-w-[58%] shrink-0 [&>*]:px-5">{primaryAction(true)}</div>
                </div>
            </div>
            <div className="h-[72px] md:hidden" aria-hidden />

            <Dialog open={confirmOpen} onOpenChange={(o) => !borrowing && setConfirmOpen(o)}>
                <DialogContent className="sm:max-w-md">
                    <DialogHeader>
                        <DialogTitle className="font-serif text-[21px] leading-[26px] font-semibold">Pinjam &ldquo;{book.title}&rdquo;?</DialogTitle>
                        <DialogDescription>Permintaan Anda dikirim ke pustakawan untuk disetujui.</DialogDescription>
                    </DialogHeader>
                    <ul className="space-y-2 rounded-2xl bg-accent/60 p-4 text-sm dark:bg-secondary">
                        <li className="flex justify-between gap-4"><span className="text-muted-foreground">Durasi pinjam</span><span className="font-medium tabular">{rules.loan_days} hari</span></li>
                        <li className="flex justify-between gap-4"><span className="text-muted-foreground">Ambil dalam</span><span className="font-medium tabular">{rules.pickup_days} hari setelah disetujui</span></li>
                        <li className="flex justify-between gap-4"><span className="text-muted-foreground">Maksimal pinjaman aktif</span><span className="font-medium tabular">{rules.max_active_loans}</span></li>
                    </ul>
                    <DialogFooter className="gap-2 sm:gap-2">
                        <Button variant="ghost" onClick={() => setConfirmOpen(false)} disabled={borrowing} className="h-12 px-6">Batal</Button>
                        <Button onClick={borrow} disabled={borrowing} className="h-12 px-8">
                            {borrowing && <LoaderCircle className="animate-spin" aria-hidden />}
                            Ya, pinjam
                        </Button>
                    </DialogFooter>
                </DialogContent>
            </Dialog>
        </PublicLayout>
    );
}

type ReviewForm = { rating: number; body: string };

function ReviewsBlock({ slug, reviews, myReview, canReview, ratingCount }: { slug: string; reviews: Review[]; myReview: Props['myReview']; canReview: boolean; ratingCount: number }) {
    const form = useForm<ReviewForm>({ rating: myReview?.rating ?? 0, body: myReview?.body ?? '' });

    const submit = (e: FormEvent) => {
        e.preventDefault();
        form.post(route('reviews.store', slug), { preserveScroll: true });
    };

    const remove = (id: number) => {
        router.delete(route('reviews.destroy', id), { preserveScroll: true, onSuccess: () => form.setData({ rating: 0, body: '' }) });
    };

    return (
        <section className="mt-10 border-t border-border pt-8" aria-labelledby="ulasan">
            <h2 id="ulasan" className="font-serif text-[21px] leading-[26px] font-semibold sm:text-3xl">Ulasan <span className="text-muted-foreground tabular">({ratingCount})</span></h2>

            <div className="mt-6 grid gap-10 md:grid-cols-[minmax(0,1fr)_360px]">
                <ul className="space-y-6">
                    {reviews.length === 0 && <li className="text-sm text-muted-foreground">Belum ada ulasan. Jadilah yang pertama menulis setelah membaca.</li>}
                    {reviews.map((r) => (
                        <li key={r.id} className="border-b border-border pb-6 last:border-0">
                            <div className="flex items-center justify-between gap-3">
                                <div>
                                    <p className="text-sm font-semibold">{r.author ?? 'Anggota'}{r.is_mine && <span className="ml-2 rounded-full bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Ulasan Anda</span>}</p>
                                    <p className="text-xs text-muted-foreground tabular">{formatDate(r.created_at)}</p>
                                </div>
                                <div className="flex items-center gap-1">
                                    <RatingStars value={r.rating} />
                                    {r.is_mine && (
                                        <Button variant="ghost" size="icon" aria-label="Hapus ulasan saya" onClick={() => remove(r.id)} className="text-muted-foreground">
                                            <Trash2 aria-hidden />
                                        </Button>
                                    )}
                                </div>
                            </div>
                            {r.body && <p className="mt-2 text-sm leading-relaxed whitespace-pre-line text-foreground/85">{r.body}</p>}
                        </li>
                    ))}
                </ul>

                <div className="h-fit rounded-2xl bg-surface p-5 shadow-card">
                    {canReview ? (
                        <form onSubmit={submit} className="grid gap-4">
                            <h3 className="font-semibold">{myReview ? 'Ubah ulasan Anda' : 'Tulis ulasan'}</h3>
                            <div>
                                <RatingInput value={form.data.rating} onChange={(v) => form.setData('rating', v)} />
                                {form.errors.rating && <p role="alert" className="mt-1 text-sm text-destructive">{form.errors.rating}</p>}
                            </div>
                            <div className="grid gap-2">
                                <Label htmlFor="review-body">Komentar (opsional)</Label>
                                <textarea id="review-body" rows={4} maxLength={2000} value={form.data.body} onChange={(e) => form.setData('body', e.target.value)} placeholder="Apa yang Anda suka dari buku ini?" className="w-full resize-y rounded-xl border border-input bg-surface p-3 text-base outline-none focus-visible:ring-2 focus-visible:ring-ring md:text-sm" />
                                {form.errors.body && <p role="alert" className="text-sm text-destructive">{form.errors.body}</p>}
                            </div>
                            <Button type="submit" disabled={form.processing || form.data.rating === 0} className="h-12">
                                {form.processing && <LoaderCircle className="animate-spin" aria-hidden />}
                                {myReview ? 'Perbarui ulasan' : 'Kirim ulasan'}
                            </Button>
                            {form.data.rating === 0 && <p className="text-xs text-muted-foreground">Pilih jumlah bintang untuk mengirim.</p>}
                        </form>
                    ) : (
                        <div className="grid gap-3">
                            <h3 className="font-semibold">Tulis ulasan</h3>
                            <p className="text-sm text-muted-foreground">Masuk untuk memberi rating dan ulasan.</p>
                            <Button asChild className="h-12"><Link href={route('login')}>Masuk</Link></Button>
                        </div>
                    )}
                </div>
            </div>
        </section>
    );
}
