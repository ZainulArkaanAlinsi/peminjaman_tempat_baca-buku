import { Logo } from '@/components/library/logo';
import { Link } from '@inertiajs/react';
import { BookOpen, CalendarCheck, Search } from 'lucide-react';

interface AuthLayoutProps {
    children: React.ReactNode;
    title?: string;
    description?: string;
}

const POINTS = [
    { icon: Search, text: 'Cari buku dan lihat stok eksemplar secara langsung.' },
    { icon: CalendarCheck, text: 'Ajukan pinjaman, ambil di perpustakaan saat sudah siap.' },
    { icon: BookOpen, text: 'Baca sebagian koleksi secara online, kapan saja.' },
];

const SPINES: [string, number, string][] = [
    ['#193f2d', 78, '#e9dfb8'], ['#7b2d33', 92, '#f0d9b5'], ['#223a5e', 70, '#e8dcc0'], ['#b9852b', 86, '#fbf1d6'], ['#5b3a63', 96, '#ecd9c2'],
    ['#1f6b6b', 74, '#e6ecd2'], ['#b2573a', 88, '#fbe9d0'], ['#4b5563', 80, '#eadfca'], ['#193f2d', 94, '#e9dfb8'], ['#7b2d33', 72, '#f0d9b5'],
];

/** Decorative shelf of cloth-bound spines. */
function Shelf() {
    return (
        <div aria-hidden className="mt-10">
            <div className="flex h-44 items-end gap-1.5">
                {SPINES.map(([c, h, foil], i) => (
                    <div key={i} className="relative w-9 shrink-0 rounded-t-[3px] shadow-[inset_3px_0_0_rgb(0_0_0/0.18),0_6px_12px_-6px_rgb(0_0_0/0.4)]" style={{ height: `${h}%`, backgroundColor: c, backgroundImage: 'linear-gradient(90deg, rgb(255 255 255 / 0.12), transparent 40%, rgb(0 0 0 / 0.18))' }}>
                        <span className="absolute inset-x-1.5 top-3 h-px opacity-60" style={{ backgroundColor: foil }} />
                        <span className="absolute inset-x-1.5 top-5 h-px opacity-40" style={{ backgroundColor: foil }} />
                    </div>
                ))}
            </div>
            <div className="h-2 rounded-sm bg-foreground/15" />
        </div>
    );
}

/** Centered card on mobile, split with a quiet editorial panel from lg. */
export default function AuthSimpleLayout({ children, title, description }: AuthLayoutProps) {
    return (
        <div className="grid min-h-dvh bg-background lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]">
            <aside className="hidden flex-col justify-between bg-accent p-12 text-accent-foreground lg:flex dark:bg-surface">
                <Link href={route('home')} aria-label="Buku Siap Pinjam, beranda">
                    <Logo />
                </Link>
                <div>
                    <p className="font-serif text-4xl leading-tight font-semibold tracking-tight text-balance">Pinjam buku tanpa antre, baca tanpa tergesa.</p>
                    <ul className="mt-8 space-y-4">
                        {POINTS.map(({ icon: Icon, text }) => (
                            <li key={text} className="flex items-start gap-3 text-sm text-accent-foreground/85">
                                <span className="grid size-9 shrink-0 place-items-center rounded-full bg-surface text-primary">
                                    <Icon className="size-4" aria-hidden />
                                </span>
                                <span className="pt-2">{text}</span>
                            </li>
                        ))}
                    </ul>
                    <Shelf />
                </div>
                <p className="text-xs text-accent-foreground/70">© {new Date().getFullYear()} Buku Siap Pinjam</p>
            </aside>

            <main className="flex flex-col px-5 pt-[max(1.5rem,env(safe-area-inset-top))] pb-[max(1.5rem,env(safe-area-inset-bottom))] sm:px-10">
                <Link href={route('home')} aria-label="Buku Siap Pinjam, beranda" className="flex min-h-11 items-center self-start lg:hidden">
                    <Logo />
                </Link>
                <div className="mx-auto flex w-full max-w-sm flex-1 flex-col justify-center py-8">
                    <div className="mb-6">
                        <h1 className="large-title text-balance">{title}</h1>
                        {description && <p className="mt-2 text-sm text-muted-foreground text-balance">{description}</p>}
                    </div>
                    {children}
                </div>
            </main>
        </div>
    );
}
