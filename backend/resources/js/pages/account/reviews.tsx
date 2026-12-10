import { ConfirmDialog } from '@/components/admin/common';
import { BookCover } from '@/components/library/book-cover';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { RatingStars } from '@/components/library/rating-stars';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import { formatDate } from '@/lib/format';
import type { Paginated, Review } from '@/types';
import { Link, router } from '@inertiajs/react';
import { MessageSquareText } from 'lucide-react';
import { useState } from 'react';

export default function Reviews({ reviews }: { reviews: Paginated<Review> }) {
    const [target, setTarget] = useState<Review | null>(null);
    const [busy, setBusy] = useState(false);

    const remove = () => {
        if (!target) return;
        router.delete(route('reviews.destroy', target.id), {
            preserveScroll: true,
            onStart: () => setBusy(true),
            onFinish: () => setBusy(false),
            onSuccess: () => setTarget(null),
        });
    };

    return (
        <AccountLayout title="Ulasan" description="Ulasan yang pernah kamu tulis.">
            <Seo title="Ulasan saya" noindex />
            {reviews.data.length === 0 ? (
                <EmptyState icon={MessageSquareText} title="Belum ada ulasan" description="Setelah membaca atau meminjam, bagikan pendapatmu di halaman buku." />
            ) : (
                <ul className="space-y-3">
                    {reviews.data.map((r) => (
                        <li key={r.id} className="flex gap-4 rounded-2xl border border-border/70 bg-surface shadow-card p-4">
                            {r.book && (
                                <Link href={route('books.show', r.book.slug)} className="w-14 shrink-0 sm:w-16" aria-label={`Buka ${r.book.title}`}>
                                    <BookCover src={r.book.cover_url} title={r.book.title} />
                                </Link>
                            )}
                            <div className="min-w-0 flex-1">
                                {r.book && (
                                    <h3 className="line-clamp-1 font-serif text-lg font-semibold">
                                        <Link href={route('books.show', r.book.slug)} className="hover:underline">
                                            {r.book.title}
                                        </Link>
                                    </h3>
                                )}
                                <div className="mt-1 flex items-center gap-3">
                                    <RatingStars value={r.rating} size="md" />
                                    <span className="text-xs text-muted-foreground tabular">{formatDate(r.created_at)}</span>
                                    {r.is_hidden && <span className="rounded-full bg-secondary px-2 py-0.5 text-xs text-muted-foreground">Disembunyikan admin</span>}
                                </div>
                                {r.body && <p className="mt-2 text-sm whitespace-pre-line">{r.body}</p>}
                                <Button variant="ghost" className="mt-2 -ml-3 h-11 text-destructive hover:text-destructive md:h-10" onClick={() => setTarget(r)}>
                                    Hapus ulasan
                                </Button>
                            </div>
                        </li>
                    ))}
                </ul>
            )}
            <Pagination links={reviews.meta.links} className="mt-8" />
            <ConfirmDialog
                open={target !== null}
                onOpenChange={(o) => !o && setTarget(null)}
                title="Hapus ulasan ini?"
                description="Ulasan hilang dari halaman buku dan tidak bisa dikembalikan."
                confirmLabel="Hapus"
                destructive
                processing={busy}
                onConfirm={remove}
            />
        </AccountLayout>
    );
}
