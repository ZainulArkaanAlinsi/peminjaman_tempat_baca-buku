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

/** Centered card on mobile, split with a quiet editorial panel from lg. */
export default function AuthSimpleLayout({ children, title, description }: AuthLayoutProps) {
    return (
        <div className="grid min-h-dvh bg-background lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]">
            <aside className="hidden flex-col justify-between bg-surface p-12 lg:flex">
                <Link href={route('home')} aria-label="Buku Siap Pinjam, beranda">
                    <Logo />
                </Link>
                <div>
                    <p className="font-serif text-4xl leading-tight font-medium tracking-tight text-balance">Pinjam buku tanpa antre, baca tanpa tergesa.</p>
                    <ul className="mt-8 space-y-4">
                        {POINTS.map(({ icon: Icon, text }) => (
                            <li key={text} className="flex items-start gap-3 text-sm text-muted-foreground">
                                <span className="grid size-9 shrink-0 place-items-center rounded-xl bg-accent text-accent-foreground">
                                    <Icon className="size-4" aria-hidden />
                                </span>
                                <span className="pt-2">{text}</span>
                            </li>
                        ))}
                    </ul>
                </div>
                <p className="text-xs text-muted-foreground">© {new Date().getFullYear()} Buku Siap Pinjam</p>
            </aside>

            <main className="flex flex-col px-5 py-8 sm:px-10">
                <Link href={route('home')} aria-label="Buku Siap Pinjam, beranda" className="self-start lg:hidden">
                    <Logo />
                </Link>
                <div className="mx-auto flex w-full max-w-sm flex-1 flex-col justify-center py-10">
                    <div className="mb-8">
                        <h1 className="font-serif text-3xl leading-tight font-medium tracking-tight text-balance">{title}</h1>
                        {description && <p className="mt-2 text-sm text-muted-foreground text-balance">{description}</p>}
                    </div>
                    {children}
                </div>
            </main>
        </div>
    );
}
