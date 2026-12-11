import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import { formatRelative } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { AppNotification, Paginated, SharedData } from '@/types';
import { router, usePage } from '@inertiajs/react';
import { Bell } from 'lucide-react';

export default function Notifications({ notifications }: { notifications: Paginated<AppNotification> }) {
    const unread = usePage<SharedData>().props.unreadNotifications;

    const open = (n: AppNotification) => {
        const go = () => n.book_slug && router.visit(`/buku/${n.book_slug}`);
        if (n.read) return go();
        router.post(route('account.notifications.read', n.id), {}, { preserveScroll: true, onSuccess: go });
    };

    return (
        <AccountLayout
            title="Notifikasi"
            description="Kabar terbaru soal pinjamanmu."
            actions={
                unread > 0 ? (
                    <Button variant="outline" className="h-11" onClick={() => router.post(route('account.notifications.readAll'), {}, { preserveScroll: true })}>
                        Tandai semua dibaca
                    </Button>
                ) : undefined
            }
        >
            <Seo title="Notifikasi" noindex />
            {notifications.data.length === 0 ? (
                <EmptyState icon={Bell} title="Belum ada notifikasi" description="Persetujuan, pengingat jatuh tempo, dan kabar lain akan muncul di sini." />
            ) : (
                <ul className="divide-y divide-border overflow-hidden rounded-2xl bg-surface shadow-card">
                    {notifications.data.map((n) => (
                        <li key={n.id}>
                            <button onClick={() => open(n)} className={cn('flex min-h-14 w-full items-start gap-3 px-4 py-3.5 text-left transition-colors hover:bg-accent/50', !n.read && 'bg-accent/40')}>
                                <span className={cn('mt-2 size-2 shrink-0 rounded-full', n.read ? 'bg-transparent' : 'bg-primary')} aria-hidden />
                                <span className="min-w-0 flex-1">
                                    <span className={cn('block text-sm', n.read ? 'font-medium' : 'font-semibold')}>
                                        {n.title}
                                        {!n.read && <span className="sr-only"> (belum dibaca)</span>}
                                    </span>
                                    <span className="mt-0.5 block text-sm text-muted-foreground">{n.body}</span>
                                    <span className="mt-1 block text-xs text-muted-foreground">{formatRelative(n.created_at)}</span>
                                </span>
                            </button>
                        </li>
                    ))}
                </ul>
            )}
            <Pagination links={notifications.meta.links} className="mt-8" />
        </AccountLayout>
    );
}
