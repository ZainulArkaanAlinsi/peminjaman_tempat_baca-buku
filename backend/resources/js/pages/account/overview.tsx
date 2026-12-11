import { LoanCard } from '@/components/account/loan-card';
import { BookCover } from '@/components/library/book-cover';
import { EmptyState } from '@/components/library/empty-state';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import { formatNumber, formatRelative } from '@/lib/format';
import type { AppNotification, LibraryRules, Loan, SharedData } from '@/types';
import { Link, usePage } from '@inertiajs/react';
import { Bell, BookMarked, ChevronRight, Heart, LogOut, MessageSquareText, Settings } from 'lucide-react';

interface Props {
    activeLoans: { data: Loan[] };
    counts: { active: number; overdue: number; returned: number; favorites: number; reviews: number };
    reading: { slug: string; title: string; cover_url: string | null; percent: number; chapter: number }[];
    notifications: { data: AppNotification[] };
    rules: LibraryRules;
}

function Tile({ label, value, tone }: { label: string; value: number; tone?: 'destructive' }) {
    return (
        <div className="rounded-2xl bg-surface p-4 shadow-card">
            <p className="text-xs font-medium text-muted-foreground">{label}</p>
            <p className={`mt-1 font-serif text-3xl font-semibold tabular ${tone === 'destructive' && value > 0 ? 'text-destructive' : ''}`}>{formatNumber(value)}</p>
        </div>
    );
}

export default function Overview({ activeLoans, counts, reading, notifications, rules }: Props) {
    const { auth } = usePage<SharedData>().props;
    const first = auth.user?.name.split(' ')[0] ?? '';

    return (
        <AccountLayout title={`Halo, ${first}`} description="Ringkasan pinjaman dan bacaanmu.">
            <Seo title="Akun saya" noindex />
            <div className="space-y-8 md:space-y-10">
                <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
                    <Tile label="Pinjaman aktif" value={counts.active} />
                    <Tile label="Terlambat" value={counts.overdue} tone="destructive" />
                    <Tile label="Sudah dikembalikan" value={counts.returned} />
                    <Tile label="Favorit" value={counts.favorites} />
                </div>

                <section aria-labelledby="active-loans" className="space-y-4">
                    <div className="flex items-center justify-between">
                        <h2 id="active-loans" className="font-serif text-[21px] leading-[26px] font-semibold">
                            Peminjaman aktif
                        </h2>
                        <Link href="/akun/peminjaman" className="inline-flex min-h-11 items-center text-sm font-semibold text-primary hover:underline">
                            Lihat semua
                        </Link>
                    </div>
                    {activeLoans.data.length === 0 ? (
                        <EmptyState
                            icon={BookMarked}
                            title="Belum ada peminjaman aktif"
                            description="Cari buku di katalog, lalu ajukan pinjam. Petugas akan menyiapkannya di meja layanan."
                            action={
                                <Button asChild className="h-11 px-6">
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
                        <h2 id="continue" className="font-serif text-[21px] leading-[26px] font-semibold">
                            Lanjutkan membaca
                        </h2>
                        <ul className="grid grid-cols-2 gap-4 sm:grid-cols-4">
                            {reading.map((r) => (
                                <li key={r.slug}>
                                    <Link href={route('reader.show', [r.slug, r.chapter])} className="press group block">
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
                            <h2 id="latest-notif" className="font-serif text-[21px] leading-[26px] font-semibold">
                                Notifikasi terbaru
                            </h2>
                            <Link href="/akun/notifikasi" className="inline-flex min-h-11 items-center text-sm font-semibold text-primary hover:underline">
                                Lihat semua
                            </Link>
                        </div>
                        <ul className="divide-y divide-border overflow-hidden rounded-2xl bg-surface shadow-card">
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

                <section aria-labelledby="menu-akun" className="space-y-3">
                    <h2 id="menu-akun" className="font-serif text-[21px] leading-[26px] font-semibold">
                        Akun
                    </h2>
                    <div className="rounded-2xl bg-surface p-4 shadow-card">
                        <div className="flex items-center gap-3">
                            <span className="grid size-12 shrink-0 place-items-center rounded-full bg-primary text-lg font-semibold text-primary-foreground">{auth.user?.name.charAt(0).toUpperCase()}</span>
                            <div className="min-w-0">
                                <p className="truncate font-semibold">{auth.user?.name}</p>
                                <p className="truncate text-sm text-muted-foreground">{auth.user?.email}</p>
                            </div>
                        </div>
                    </div>
                    <ul className="divide-y divide-border overflow-hidden rounded-2xl bg-surface shadow-card">
                        {[
                            { label: 'Favorit', href: '/akun/favorit', icon: Heart, count: counts.favorites },
                            { label: 'Ulasan saya', href: '/akun/ulasan', icon: MessageSquareText, count: counts.reviews },
                            { label: 'Notifikasi', href: '/akun/notifikasi', icon: Bell },
                            { label: 'Pengaturan akun', href: '/settings/profile', icon: Settings },
                        ].map(({ label, href, icon: Icon, count }) => (
                            <li key={href}>
                                <Link href={href} className="flex min-h-12 items-center gap-3 px-4 text-[15px] font-medium transition-colors hover:bg-accent/50">
                                    <Icon className="size-5 text-primary" aria-hidden />
                                    <span className="flex-1">{label}</span>
                                    {count !== undefined && <span className="text-sm text-muted-foreground tabular">{formatNumber(count)}</span>}
                                    <ChevronRight className="size-4 text-muted-foreground" aria-hidden />
                                </Link>
                            </li>
                        ))}
                        <li>
                            <Link href={route('logout')} method="post" as="button" className="flex min-h-12 w-full items-center gap-3 px-4 text-left text-[15px] font-medium text-destructive transition-colors hover:bg-destructive/8">
                                <LogOut className="size-5" aria-hidden />
                                Keluar
                            </Link>
                        </li>
                    </ul>
                </section>
            </div>
        </AccountLayout>
    );
}
