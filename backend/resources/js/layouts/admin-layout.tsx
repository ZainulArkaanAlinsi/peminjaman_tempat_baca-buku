import { FlashToaster } from '@/components/library/flash-toaster';
import { PwaManager } from '@/components/library/pwa';
import { LogoMark } from '@/components/library/logo';
import { Sheet, SheetContent, SheetTitle, SheetTrigger } from '@/components/ui/sheet';
import { cn } from '@/lib/utils';
import type { SharedData } from '@/types';
import { Head, Link, usePage } from '@inertiajs/react';
import { ArrowUpRight, BarChart3, BookCopy, BookMarked, Building2, FolderTree, LayoutDashboard, LogOut, Menu, MessageSquareText, PenLine, ScrollText, Settings2, Users } from 'lucide-react';
import type { ReactNode } from 'react';

const GROUPS = [
    {
        title: 'Operasional',
        items: [
            { label: 'Ringkasan', href: '/admin', icon: LayoutDashboard, exact: true },
            { label: 'Peminjaman', href: '/admin/peminjaman', icon: BookMarked },
            { label: 'Anggota', href: '/admin/anggota', icon: Users },
        ],
    },
    {
        title: 'Koleksi',
        items: [
            { label: 'Buku & stok', href: '/admin/buku', icon: BookCopy },
            { label: 'Kategori', href: '/admin/data/kategori', icon: FolderTree },
            { label: 'Penulis', href: '/admin/data/penulis', icon: PenLine },
            { label: 'Penerbit', href: '/admin/data/penerbit', icon: Building2 },
            { label: 'Ulasan', href: '/admin/ulasan', icon: MessageSquareText },
        ],
    },
    {
        title: 'Analitik',
        items: [
            { label: 'Laporan', href: '/admin/laporan', icon: BarChart3 },
            { label: 'Log aktivitas', href: '/admin/log', icon: ScrollText },
            { label: 'Pengaturan', href: '/admin/pengaturan', icon: Settings2 },
        ],
    },
];

function NavList({ path }: { path: string }) {
    return (
        <nav aria-label="Navigasi admin" className="space-y-6">
            {GROUPS.map((g) => (
                <div key={g.title}>
                    <p className="px-3 pb-1.5 text-[11px] font-semibold tracking-wider text-muted-foreground uppercase">{g.title}</p>
                    <ul className="space-y-0.5">
                        {g.items.map(({ label, href, icon: Icon, exact }) => {
                            const active = exact ? path === href : path.startsWith(href);
                            return (
                                <li key={href}>
                                    <Link href={href} aria-current={active ? 'page' : undefined} className={cn('flex h-10 items-center gap-2.5 rounded-[10px] px-3 text-sm transition-colors', active ? 'bg-sidebar-accent font-semibold text-sidebar-accent-foreground' : 'text-sidebar-foreground hover:bg-sidebar-accent/60')}>
                                        <Icon className="size-4" aria-hidden />
                                        {label}
                                    </Link>
                                </li>
                            );
                        })}
                    </ul>
                </div>
            ))}
        </nav>
    );
}

function SidebarFooter() {
    const { auth } = usePage<SharedData>().props;
    return (
        <div className="space-y-1 border-t-[0.5px] border-sidebar-border pt-3">
            <Link href="/" className="flex h-10 items-center gap-2.5 rounded-lg px-3 text-sm text-sidebar-foreground hover:bg-sidebar-accent/60">
                <ArrowUpRight className="size-4" aria-hidden /> Lihat situs
            </Link>
            <Link href={route('logout')} method="post" as="button" className="flex h-10 w-full items-center gap-2.5 rounded-lg px-3 text-sm text-sidebar-foreground hover:bg-sidebar-accent/60">
                <LogOut className="size-4" aria-hidden /> Keluar
            </Link>
            <p className="truncate px-3 pt-2 text-xs text-muted-foreground">{auth.user?.email}</p>
        </div>
    );
}

export default function AdminLayout({ title, description, actions, children }: { title: string; description?: string; actions?: ReactNode; children: ReactNode }) {
    const path = new URL(usePage().url, 'http://x').pathname;
    return (
        <div className="min-h-dvh bg-background">
            <Head>
                <title>{`${title} · Admin`}</title>
                <meta name="robots" content="noindex, nofollow" />
            </Head>
            <aside className="fixed inset-y-0 left-0 hidden w-60 flex-col border-r-[0.5px] border-sidebar-border bg-sidebar px-3 py-4 backdrop-blur-2xl backdrop-saturate-150 lg:flex">
                <Link href="/admin" className="mb-6 flex items-center gap-2.5 px-2">
                    <LogoMark className="size-7" />
                    <span className="text-sm font-semibold">Buku Siap Pinjam</span>
                    <span className="ml-auto rounded-md bg-sidebar-accent px-1.5 py-0.5 text-[10px] font-semibold tracking-wide text-muted-foreground uppercase">Admin</span>
                </Link>
                <div className="flex-1 overflow-y-auto">
                    <NavList path={path} />
                </div>
                <SidebarFooter />
            </aside>
            <div className="lg:pl-60">
                <header className="glass hairline-b sticky top-0 z-30 flex h-14 items-center gap-3 px-4 lg:hidden">
                    <Sheet>
                        <SheetTrigger className="grid size-11 place-items-center rounded-lg hover:bg-secondary" aria-label="Buka menu">
                            <Menu className="size-5" />
                        </SheetTrigger>
                        <SheetContent side="left" className="flex w-72 flex-col bg-sidebar p-3">
                            <SheetTitle className="mb-4 flex items-center gap-2 px-2 pt-1 text-sm">
                                <LogoMark className="size-7" /> Admin
                            </SheetTitle>
                            <div className="flex-1 overflow-y-auto">
                                <NavList path={path} />
                            </div>
                            <SidebarFooter />
                        </SheetContent>
                    </Sheet>
                    <span className="truncate text-sm font-semibold">{title}</span>
                </header>
                <main className="mx-auto max-w-7xl px-4 py-6 sm:px-6 lg:px-10 lg:py-10">
                    <div className="mb-6 flex flex-wrap items-end justify-between gap-4">
                        <div>
                            <h1 className="large-title">{title}</h1>
                            {description && <p className="mt-1 text-sm text-muted-foreground">{description}</p>}
                        </div>
                        {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
                    </div>
                    {children}
                </main>
            </div>
            <FlashToaster />
            <PwaManager offerInstall={false} />
        </div>
    );
}
