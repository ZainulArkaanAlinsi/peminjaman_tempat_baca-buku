import { ConfirmDialog, TAP } from '@/components/admin/common';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { RatingStars } from '@/components/library/rating-stars';
import { Button } from '@/components/ui/button';
import AdminLayout from '@/layouts/admin-layout';
import { formatDate } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { Paginated, Review } from '@/types';
import { Link, router } from '@inertiajs/react';
import { Eye, EyeOff, MessageSquareText, Trash2 } from 'lucide-react';
import { useState } from 'react';

export default function AdminReviews({ reviews, filters }: { reviews: Paginated<Review>; filters: { hidden: boolean } }) {
    const [target, setTarget] = useState<Review | null>(null);
    const [busy, setBusy] = useState(false);

    const go = (hidden: boolean) => router.get('/admin/ulasan', hidden ? { hidden: 1 } : {}, { preserveState: true, preserveScroll: true, replace: true });
    const toggle = (r: Review) => router.post(route('admin.reviews.toggle', r.id), {}, { preserveScroll: true });
    const remove = () => {
        if (!target) return;
        router.delete(route('admin.reviews.destroy', target.id), { preserveScroll: true, onStart: () => setBusy(true), onFinish: () => setBusy(false), onSuccess: () => setTarget(null) });
    };

    return (
        <AdminLayout title="Ulasan" description="Moderasi ulasan anggota.">
            <div className="space-y-4">
                <div role="tablist" aria-label="Status ulasan" className="inline-flex rounded-lg bg-secondary p-1">
                    {[
                        { v: false, label: 'Tampil' },
                        { v: true, label: 'Disembunyikan' },
                    ].map((t) => (
                        <button key={String(t.v)} role="tab" aria-selected={filters.hidden === t.v} onClick={() => go(t.v)} className={cn('h-11 rounded-md px-4 text-[13px] font-medium md:h-8', filters.hidden === t.v ? 'bg-background shadow-sm' : 'text-muted-foreground hover:text-foreground')}>
                            {t.label}
                        </button>
                    ))}
                </div>

                {reviews.data.length === 0 ? (
                    <EmptyState icon={MessageSquareText} title={filters.hidden ? 'Tidak ada ulasan tersembunyi' : 'Belum ada ulasan'} description="Ulasan baru dari anggota akan muncul di sini." />
                ) : (
                    <ul className="divide-y divide-border overflow-hidden rounded-xl border border-border bg-surface">
                        {reviews.data.map((r) => (
                            <li key={r.id} className="flex flex-col gap-3 p-4 md:flex-row md:items-start md:justify-between">
                                <div className="min-w-0 space-y-1">
                                    <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-[13px]">
                                        <span className="font-medium">{r.author}</span>
                                        <RatingStars value={r.rating} />
                                        <span className="text-xs text-muted-foreground tabular">{formatDate(r.created_at)}</span>
                                    </div>
                                    {r.book && (
                                        <Link href={route('books.show', r.book.slug)} className="block text-xs text-primary hover:underline">
                                            {r.book.title}
                                        </Link>
                                    )}
                                    <p className="text-[13px] whitespace-pre-line">{r.body ?? <span className="text-muted-foreground">Tanpa teks ulasan.</span>}</p>
                                </div>
                                <div className="flex shrink-0 gap-2">
                                    <Button size="sm" variant="outline" className={TAP} onClick={() => toggle(r)}>
                                        {r.is_hidden ? <Eye aria-hidden /> : <EyeOff aria-hidden />}
                                        {r.is_hidden ? 'Tampilkan' : 'Sembunyikan'}
                                    </Button>
                                    <Button size="icon" variant="ghost" className="size-11 text-destructive md:size-9" aria-label={`Hapus ulasan ${r.author}`} onClick={() => setTarget(r)}>
                                        <Trash2 aria-hidden />
                                    </Button>
                                </div>
                            </li>
                        ))}
                    </ul>
                )}
                <Pagination links={reviews.meta.links} className="pt-2" />
            </div>
            <ConfirmDialog
                open={target !== null}
                onOpenChange={(o) => !o && setTarget(null)}
                title="Hapus ulasan ini?"
                description="Ulasan dihapus permanen. Kalau hanya ingin menyembunyikan dari publik, pakai Sembunyikan."
                confirmLabel="Hapus"
                destructive
                processing={busy}
                onConfirm={remove}
            />
        </AdminLayout>
    );
}
