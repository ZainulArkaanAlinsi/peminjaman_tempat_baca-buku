import { FlashToaster } from '@/components/library/flash-toaster';
import { PwaManager } from '@/components/library/pwa';
import { Logo } from '@/components/library/logo';
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuLabel, DropdownMenuSeparator, DropdownMenuTrigger } from '@/components/ui/dropdown-menu';
import { cn } from '@/lib/utils';
import type { SharedData } from '@/types';
import { Link, router, usePage } from '@inertiajs/react';
import { Bell, BookMarked, Compass, Home, LayoutDashboard, LogOut, Search, Settings, User } from 'lucide-react';
import { type FormEvent, type ReactNode, useState } from 'react';

const NAV = [
    { label: 'Beranda', href: '/', match: (p: string) => p === '/' },
    { label: 'Katalog', href: '/katalog', match: (p: string) => p.startsWith('/katalog') || p.startsWith('/buku') },
    { label: 'Cara pinjam', href: '/halaman/bantuan', match: (p: string) => p.startsWith('/halaman/bantuan') },
    { label: 'Tentang', href: '/halaman/tentang', match: (p: string) => p.startsWith('/halaman/tentang') },
];

function HeaderSearch() {
    const [q, setQ] = useState('');
    const submit = (e: FormEvent) => {
        e.preventDefault();
        router.get('/katalog', q ? { q } : {});
    };
    return (
        <form onSubmit={submit} role="search" className="relative hidden w-64 lg:block">
            <Search className="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden />
            <input
                value={q}
                onChange={(e) => setQ(e.target.value)}
                type="search"
                placeholder="Cari judul, penulis, ISBN"
                aria-label="Cari buku"
                className="h-10 w-full rounded-full bg-secondary/80 pr-4 pl-10 text-sm placeholder:text-muted-foreground focus:bg-surface focus:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            />
        </form>
    );
}

function AccountMenu() {
    const { auth, unreadNotifications } = usePage<SharedData>().props;
    const user = auth.user;
    if (!user) {
        return (
            <div className="flex items-center gap-1">
                <Link href={route('login')} className="hidden h-10 items-center rounded-full px-4 text-sm font-medium hover:bg-secondary sm:inline-flex">
                    Masuk
                </Link>
                <Link href={route('register')} className="inline-flex h-10 items-center rounded-full bg-primary px-4 text-sm font-semibold text-primary-foreground transition-transform active:scale-[0.97]">
                    Daftar
                </Link>
            </div>
        );
    }
    return (
        <div className="flex items-center gap-1">
            <Link href={route('account.notifications')} className="relative grid size-11 place-items-center rounded-full hover:bg-secondary" aria-label={`Notifikasi, ${unreadNotifications} belum dibaca`}>
                <Bell className="size-5" aria-hidden />
                {unreadNotifications > 0 && (
                    <span className="absolute top-1.5 right-1.5 grid min-w-4.5 place-items-center rounded-full bg-destructive px-1 text-[10px] leading-4.5 font-semibold text-destructive-foreground tabular">
                        {unreadNotifications > 9 ? '9+' : unreadNotifications}
                    </span>
                )}
            </Link>
            <DropdownMenu>
                <DropdownMenuTrigger className="grid size-11 place-items-center rounded-full hover:bg-secondary" aria-label="Menu akun">
                    <span className="grid size-8 place-items-center rounded-full bg-primary text-sm font-semibold text-primary-foreground">{user.name.charAt(0).toUpperCase()}</span>
                </DropdownMenuTrigger>
                <DropdownMenuContent align="end" className="w-60 rounded-2xl p-1.5">
                    <DropdownMenuLabel className="px-2.5 py-2">
                        <p className="truncate text-sm font-semibold">{user.name}</p>
                        <p className="truncate text-xs font-normal text-muted-foreground">{user.email}</p>
                    </DropdownMenuLabel>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem asChild className="h-10 rounded-lg">
                        <Link href={route('dashboard')}><User className="size-4" /> Akun saya</Link>
                    </DropdownMenuItem>
                    <DropdownMenuItem asChild className="h-10 rounded-lg">
                        <Link href={route('account.loans')}><BookMarked className="size-4" /> Peminjaman</Link>
                    </DropdownMenuItem>
                    {user.is_admin && (
                        <DropdownMenuItem asChild className="h-10 rounded-lg">
                            <Link href={route('admin.dashboard')}><LayoutDashboard className="size-4" /> Dasbor admin</Link>
                        </DropdownMenuItem>
                    )}
                    <DropdownMenuItem asChild className="h-10 rounded-lg">
                        <Link href={route('profile.edit')}><Settings className="size-4" /> Pengaturan</Link>
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem asChild className="h-10 rounded-lg">
                        <Link href={route('logout')} method="post" as="button" className="w-full"><LogOut className="size-4" /> Keluar</Link>
                    </DropdownMenuItem>
                </DropdownMenuContent>
            </DropdownMenu>
        </div>
    );
}

/** Mobile bottom tab bar: thumb-reachable primary navigation. */
function TabBar() {
    const { auth } = usePage<SharedData>().props;
    const path = new URL(usePage().url, 'http://x').pathname;
    const tabs = [
        { label: 'Beranda', href: '/', icon: Home, active: path === '/' },
        { label: 'Katalog', href: '/katalog', icon: Compass, active: path.startsWith('/katalog') || path.startsWith('/buku') },
        { label: 'Pinjaman', href: auth.user ? '/akun/peminjaman' : '/login', icon: BookMarked, active: path.startsWith('/akun/peminjaman') },
        { label: 'Akun', href: auth.user ? '/akun' : '/login', icon: User, active: path === '/akun' || (path.startsWith('/akun') && !path.startsWith('/akun/peminjaman')) },
    ];
    return (
        <nav aria-label="Navigasi utama" className="glass safe-bottom fixed inset-x-0 bottom-0 z-40 border-t-[0.5px] border-border pt-1.5 md:hidden">
            <ul className="mx-auto grid max-w-md grid-cols-4">
                {tabs.map(({ label, href, icon: Icon, active }) => (
                    <li key={label}>
                        <Link href={href} className={cn('flex min-h-12 flex-col items-center justify-center gap-0.5 text-[11px] font-medium', active ? 'text-primary' : 'text-muted-foreground')} aria-current={active ? 'page' : undefined}>
                            <Icon className="size-[22px]" strokeWidth={active ? 2.2 : 1.7} aria-hidden />
                            {label}
                        </Link>
                    </li>
                ))}
            </ul>
        </nav>
    );
}

function Footer() {
    return (
        <footer className="mt-24 border-t-[0.5px] border-border pb-28 md:pb-12">
            <div className="mx-auto grid max-w-6xl gap-10 px-5 pt-12 sm:px-8 md:grid-cols-[1.4fr_1fr_1fr_1fr]">
                <div>
                    <Logo />
                    <p className="mt-4 max-w-xs text-sm text-muted-foreground">Perpustakaan yang bisa kamu bawa ke mana saja. Pinjam buku cetak, baca karya klasik, simpan favorit, semua dari satu akun.</p>
                </div>
                {[
                    { title: 'Jelajahi', links: [['Katalog', '/katalog'], ['Buku terpopuler', '/katalog?sort=popular'], ['Bisa dibaca online', '/katalog?category=klasik']] },
                    { title: 'Bantuan', links: [['Cara pinjam', '/halaman/bantuan'], ['FAQ', '/halaman/faq'], ['Kontak', '/halaman/kontak']] },
                    { title: 'Tentang', links: [['Tentang kami', '/halaman/tentang'], ['Syarat layanan', '/halaman/syarat'], ['Kebijakan privasi', '/halaman/privasi']] },
                ].map((col) => (
                    <div key={col.title}>
                        <h2 className="text-xs font-semibold tracking-wider text-muted-foreground uppercase">{col.title}</h2>
                        <ul className="mt-3 space-y-1">
                            {col.links.map(([label, href]) => (
                                <li key={href}>
                                    <Link href={href} className="inline-flex min-h-9 items-center text-sm hover:text-primary">{label}</Link>
                                </li>
                            ))}
                        </ul>
                    </div>
                ))}
            </div>
            <p className="mx-auto mt-10 max-w-6xl px-5 text-xs text-muted-foreground sm:px-8">© {new Date().getFullYear()} Buku Siap Pinjam.</p>
        </footer>
    );
}

export default function PublicLayout({ children, className }: { children: ReactNode; className?: string }) {
    const path = new URL(usePage().url, 'http://x').pathname;
    return (
        <div className="min-h-dvh bg-background">
            <a href="#konten" className="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:rounded-full focus:bg-primary focus:px-4 focus:py-2 focus:text-primary-foreground">
                Lewati ke konten
            </a>
            <header className="glass hairline-b sticky top-0 z-40">
                <div className="mx-auto flex h-16 max-w-6xl items-center gap-6 px-5 sm:px-8">
                    <Link href="/" aria-label="Buku Siap Pinjam, beranda" className="shrink-0">
                        <Logo />
                    </Link>
                    <nav aria-label="Navigasi" className="hidden items-center gap-1 md:flex">
                        {NAV.map((n) => (
                            <Link key={n.href} href={n.href} className={cn('inline-flex h-10 items-center rounded-full px-3.5 text-sm font-medium transition-colors', n.match(path) ? 'bg-secondary text-foreground' : 'text-muted-foreground hover:text-foreground')}>
                                {n.label}
                            </Link>
                        ))}
                    </nav>
                    <div className="ml-auto flex items-center gap-2">
                        <HeaderSearch />
                        <AccountMenu />
                    </div>
                </div>
            </header>
            <main id="konten" className={cn('pb-24 md:pb-0', className)}>{children}</main>
            <Footer />
            <TabBar />
            <FlashToaster />
            <PwaManager />
        </div>
    );
}
