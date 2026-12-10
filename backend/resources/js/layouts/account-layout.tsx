import PublicLayout from '@/layouts/public-layout';
import { cn } from '@/lib/utils';
import type { SharedData } from '@/types';
import { Link, usePage } from '@inertiajs/react';
import { Bell, BookMarked, Heart, LayoutGrid, MessageSquareText, Settings } from 'lucide-react';
import type { ReactNode } from 'react';

const ITEMS = [
    { label: 'Ringkasan', href: '/akun', icon: LayoutGrid, exact: true },
    { label: 'Peminjaman', href: '/akun/peminjaman', icon: BookMarked },
    { label: 'Favorit', href: '/akun/favorit', icon: Heart },
    { label: 'Ulasan', href: '/akun/ulasan', icon: MessageSquareText },
    { label: 'Notifikasi', href: '/akun/notifikasi', icon: Bell },
    { label: 'Pengaturan', href: '/settings/profile', icon: Settings },
];

export default function AccountLayout({ title, description, actions, children }: { title: string; description?: string; actions?: ReactNode; children: ReactNode }) {
    const page = usePage<SharedData>();
    const path = new URL(page.url, 'http://x').pathname;
    const unread = page.props.unreadNotifications;

    return (
        <PublicLayout>
            <div className="mx-auto max-w-6xl px-5 pt-8 sm:px-8 md:pt-12">
                <div className="md:grid md:grid-cols-[220px_1fr] md:gap-10">
                    <nav aria-label="Menu akun" className="-mx-5 mb-6 overflow-x-auto px-5 scrollbar-none md:mx-0 md:mb-0 md:px-0">
                        <ul className="flex gap-2 md:sticky md:top-24 md:flex-col md:gap-0.5">
                            {ITEMS.map(({ label, href, icon: Icon, exact }) => {
                                const active = exact ? path === href : path.startsWith(href);
                                return (
                                    <li key={href} className="shrink-0">
                                        <Link
                                            href={href}
                                            aria-current={active ? 'page' : undefined}
                                            className={cn(
                                                'flex h-10 items-center gap-2.5 rounded-full px-4 text-sm font-medium whitespace-nowrap transition-colors md:h-11 md:rounded-xl md:px-3',
                                                active ? 'bg-foreground text-background md:bg-secondary md:text-foreground' : 'bg-secondary/70 text-muted-foreground hover:text-foreground md:bg-transparent',
                                            )}
                                        >
                                            <Icon className="size-4" aria-hidden />
                                            {label}
                                            {label === 'Notifikasi' && unread > 0 && <span className="ml-auto rounded-full bg-destructive px-1.5 text-[11px] font-semibold text-destructive-foreground tabular">{unread}</span>}
                                        </Link>
                                    </li>
                                );
                            })}
                        </ul>
                    </nav>
                    <section className="min-w-0">
                        <div className="mb-6 flex flex-wrap items-end justify-between gap-4">
                            <div>
                                <h1 className="font-serif text-3xl font-medium tracking-tight sm:text-4xl">{title}</h1>
                                {description && <p className="mt-1.5 text-muted-foreground">{description}</p>}
                            </div>
                            {actions}
                        </div>
                        {children}
                    </section>
                </div>
            </div>
        </PublicLayout>
    );
}
