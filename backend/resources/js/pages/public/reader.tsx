import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle, SheetTrigger } from '@/components/ui/sheet';
import { cn } from '@/lib/utils';
import { Link } from '@inertiajs/react';
import { ArrowLeft, ChevronLeft, ChevronRight, List } from 'lucide-react';
import { useEffect, useState } from 'react';

interface Props {
    book: { title: string; slug: string; author: string };
    chapter: { position: number; title: string; body: string };
    chapters: { position: number; title: string }[];
    total: number;
}

const SIZES = [16, 17, 18, 19, 21, 23, 26];
const DEFAULT_INDEX = 3;
const KEY = 'reader-font-size';

function readSize(): number {
    if (typeof window === 'undefined') return DEFAULT_INDEX;
    const raw = Number(window.localStorage.getItem(KEY));
    return Number.isInteger(raw) && raw >= 0 && raw < SIZES.length ? raw : DEFAULT_INDEX;
}

export default function Reader({ book, chapter, chapters, total }: Props) {
    const [sizeIdx, setSizeIdx] = useState(readSize);
    const [progress, setProgress] = useState(0);
    const [listOpen, setListOpen] = useState(false);

    useEffect(() => {
        window.localStorage.setItem(KEY, String(sizeIdx));
    }, [sizeIdx]);

    useEffect(() => {
        window.scrollTo({ top: 0 });
        const onScroll = () => {
            const max = document.documentElement.scrollHeight - window.innerHeight;
            setProgress(max > 0 ? Math.min(100, Math.max(0, (window.scrollY / max) * 100)) : 100);
        };
        onScroll();
        window.addEventListener('scroll', onScroll, { passive: true });
        return () => window.removeEventListener('scroll', onScroll);
    }, [chapter.position]);

    const prev = chapter.position > 1 ? chapter.position - 1 : null;
    const next = chapter.position < total ? chapter.position + 1 : null;
    const nav = 'press inline-flex h-12 items-center gap-1.5 rounded-full px-5 text-sm font-semibold transition-colors';

    return (
        <div className="min-h-dvh bg-background">
            <Seo title={`${chapter.title} · ${book.title}`} description={`Baca ${book.title} oleh ${book.author} secara online.`} noindex />

            <header className="glass hairline-b safe-top sticky top-0 z-40">
                <div className="mx-auto flex h-14 max-w-3xl items-center gap-2 px-3 sm:px-5">
                    <Button asChild variant="ghost" size="icon" className="size-11 shrink-0 rounded-full">
                        <Link href={route('books.show', book.slug)} aria-label="Kembali ke halaman buku"><ArrowLeft aria-hidden /></Link>
                    </Button>
                    <div className="min-w-0 flex-1 text-center">
                        <p className="truncate text-sm font-semibold">{book.title}</p>
                        <p className="truncate text-xs text-muted-foreground tabular">Bab {chapter.position} dari {total}</p>
                    </div>
                    <div className="flex shrink-0 items-center">
                        <Button variant="ghost" size="icon" aria-label="Perkecil huruf" disabled={sizeIdx === 0} onClick={() => setSizeIdx((i) => Math.max(0, i - 1))} className="size-11 rounded-full text-sm font-semibold">A-</Button>
                        <Button variant="ghost" size="icon" aria-label="Perbesar huruf" disabled={sizeIdx === SIZES.length - 1} onClick={() => setSizeIdx((i) => Math.min(SIZES.length - 1, i + 1))} className="size-11 rounded-full text-base font-semibold">A+</Button>
                        <Sheet open={listOpen} onOpenChange={setListOpen}>
                            <SheetTrigger asChild>
                                <Button variant="ghost" size="icon" aria-label="Daftar bab" className="size-11 rounded-full"><List aria-hidden /></Button>
                            </SheetTrigger>
                            <SheetContent side="right" className="w-[88%] overflow-y-auto">
                                <SheetHeader className="text-left">
                                    <SheetTitle className="font-serif text-xl font-semibold">Daftar bab</SheetTitle>
                                    <SheetDescription>{book.title}</SheetDescription>
                                </SheetHeader>
                                <ol className="mt-4 space-y-0.5">
                                    {chapters.map((c) => (
                                        <li key={c.position}>
                                            <Link href={route('reader.show', [book.slug, c.position])} onClick={() => setListOpen(false)} aria-current={c.position === chapter.position ? 'page' : undefined} className={cn('flex min-h-11 items-center gap-3 rounded-xl px-3 text-sm', c.position === chapter.position ? 'bg-accent font-semibold text-accent-foreground' : 'hover:bg-secondary')}>
                                                <span className="w-6 text-muted-foreground tabular">{c.position}</span>
                                                <span>{c.title}</span>
                                            </Link>
                                        </li>
                                    ))}
                                </ol>
                            </SheetContent>
                        </Sheet>
                    </div>
                </div>
                <div className="h-0.5 w-full bg-border/50" role="progressbar" aria-label="Kemajuan membaca bab" aria-valuemin={0} aria-valuemax={100} aria-valuenow={Math.round(progress)}>
                    <div className="h-full bg-primary transition-[width] duration-150" style={{ width: `${progress}%` }} />
                </div>
            </header>

            <main className="mx-auto max-w-[680px] px-5 pt-8 pb-[calc(4rem+env(safe-area-inset-bottom))] sm:pt-14">
                <p className="text-sm text-muted-foreground tabular">Bab {chapter.position}</p>
                <h1 className="mt-1 font-serif text-[28px] leading-[34px] font-semibold text-balance sm:text-4xl">{chapter.title}</h1>
                <div
                    className="reader-body mt-6 font-serif leading-[1.75] text-foreground/90 [&_p]:mb-[1.1em]"
                    style={{ fontSize: `${SIZES[sizeIdx]}px` }}
                    dangerouslySetInnerHTML={{ __html: chapter.body }}
                />

                <nav aria-label="Navigasi bab" className="mt-12 flex items-center justify-between gap-3 border-t border-border pt-6">
                    {prev ? (
                        <Link href={route('reader.show', [book.slug, prev])} className={cn(nav, 'bg-accent text-accent-foreground hover:bg-accent/70')}><ChevronLeft className="size-4" aria-hidden />Bab sebelumnya</Link>
                    ) : <span />}
                    {next ? (
                        <Link href={route('reader.show', [book.slug, next])} className={cn(nav, 'bg-primary text-primary-foreground hover:bg-primary/90')}>Bab berikutnya<ChevronRight className="size-4" aria-hidden /></Link>
                    ) : (
                        <Link href={route('books.show', book.slug)} className={cn(nav, 'bg-primary text-primary-foreground hover:bg-primary/90')}>Selesai membaca</Link>
                    )}
                </nav>
            </main>
        </div>
    );
}
