import { LoanCard } from '@/components/account/loan-card';
import { BookCover } from '@/components/library/book-cover';
import { EmptyState } from '@/components/library/empty-state';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import { formatNumber, formatRelative } from '@/lib/format';
import type { AppNotification, LibraryRules, Loan, SharedData } from '@/types';
import { Link, usePage } from '@inertiajs/react';
import { BookMarked } from 'lucide-react';

interface Props {
    activeLoans: { data: Loan[] };
    counts: { active: number; overdue: number; returned: number; favorites: number; reviews: number };
    reading: { slug: string; title: string; cover_url: string | null; percent: number; chapter: number }[];
    notifications: { data: AppNotification[] };
    rules: LibraryRules;
}

function Tile({ label, value, tone }: { label: string; value: number; tone?: 'destructive' }) {
    return (
        <div className="rounded-2xl border border-border/70 bg-surface shadow-card p-4">
            <p className="text-xs text-muted-foreground">{label}</p>
            <p className={`mt-1 text-3xl font-semibold tracking-tight tabular ${tone === 'destructive' && value > 0 ? 'text-destructive' : ''}`}>{formatNumber(value)}</p>
        </div>
    );
}

export default function Overview({ activeLoans, counts, reading, notifications, rules }: Props) {
    const { auth } = usePage<SharedData>().props;
    const first = auth.user?.name.split(' ')[0] ?? '';

    return (
        <AccountLayout title={`Halo, ${first}`} description="Ringkasan pinjaman dan bacaanmu.">
            <Seo title="Akun saya" noindex />
            <div className="space-y-10">
                <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
                    <Tile label="Sedang dipinjam" value={counts.active} />
                    <Tile label="Terlambat" value={counts.overdue} tone="destructive" />
                    <Tile label="Sudah dikembalikan" value={counts.returned} />
                    <Tile label="Favorit" value={counts.favorites} />
                </div>

                <section aria-labelledby="active-loans" className="space-y-4">
                    <div className="flex items-center justify-between">
                        <h2 id="active-loans" className="text-lg font-semibold">
                            Peminjaman aktif
                        </h2>
                        <Link href="/akun/peminjaman" className="text-sm text-primary hover:underline">
                            Lihat semua
                        </Link>
                    </div>
                    {activeLoans.data.length === 0 ? (
                        <EmptyState
                            icon={BookMarked}
                            title="Belum ada peminjaman aktif"
                            description="Cari buku di katalog, lalu ajukan pinjam. Petugas akan menyiapkannya di meja layanan."
                            action={
                                <Button asChild className="h-11">
                                    <Link href="/katalog">Jelajahi katalog</Link>
                                </Button>
                            }
                        />
                    ) : (
                        <div className="space-y-3">
                            {activeLoans.data.map((loan) => (
                                <LoanCard key={loan.id} loan={loan} rules={rules} />
                            ))}
                        </div>
                    )}
                </section>

                {reading.length > 0 && (
                    <section aria-labelledby="continue" className="space-y-4">
                        <h2 id="continue" className="text-lg font-semibold">
                            Lanjutkan membaca
                        </h2>
                        <ul className="grid grid-cols-2 gap-4 sm:grid-cols-4">
                            {reading.map((r) => (
                                <li key={r.slug}>
                                    <Link href={route('reader.show', [r.slug, r.chapter])} className="group block">
                                        <BookCover src={r.cover_url} title={r.title} />
                                        <p className="mt-2 line-clamp-1 text-sm font-medium">{r.title}</p>
                                        <div className="mt-1.5 h-1 overflow-hidden rounded-full bg-secondary" role="progressbar" aria-valuenow={r.percent} aria-valuemin={0} aria-valuemax={100} aria-label={`Progres membaca ${r.title}`}>
                                            <div className="h-full rounded-full bg-primary" style={{ width: `${r.percent}%` }} />
                                        </div>
                                        <p className="mt-1 text-xs text-muted-foreground tabular">{r.percent}% selesai</p>
                                    </Link>
                                </li>
                            ))}
                        </ul>
                    </section>
                )}

                {notifications.data.length > 0 && (
                    <section aria-labelledby="latest-notif" className="space-y-4">
                        <div className="flex items-center justify-between">
                            <h2 id="latest-notif" className="text-lg font-semibold">
                                Notifikasi terbaru
                            </h2>
                            <Link href="/akun/notifikasi" className="text-sm text-primary hover:underline">
                                Lihat semua
                            </Link>
                        </div>
                        <ul className="divide-y divide-border overflow-hidden rounded-2xl border border-border/70 bg-surface shadow-card">
                            {notifications.data.map((n) => (
                                <li key={n.id} className="flex gap-3 px-4 py-3">
                                    <span className={`mt-1.5 size-2 shrink-0 rounded-full ${n.read ? 'bg-transparent' : 'bg-primary'}`} aria-label={n.read ? undefined : 'Belum dibaca'} />
                                    <div className="min-w-0">
                                        <p className="text-sm font-medium">{n.title}</p>
                                        <p className="line-clamp-2 text-sm text-muted-foreground">{n.body}</p>
                                        <p className="mt-0.5 text-xs text-muted-foreground">{formatRelative(n.created_at)}</p>
                                    </div>
                                </li>
                            ))}
                        </ul>
                    </section>
                )}
            </div>
        </AccountLayout>
    );
}
