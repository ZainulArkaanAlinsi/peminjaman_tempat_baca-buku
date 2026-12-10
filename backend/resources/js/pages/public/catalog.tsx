import { BookRow } from '@/components/library/book-card';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Seo } from '@/components/library/seo';
import { BookGrid } from '@/components/public/section';
import { Button } from '@/components/ui/button';
import { Checkbox } from '@/components/ui/checkbox';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle, SheetTrigger } from '@/components/ui/sheet';
import PublicLayout from '@/layouts/public-layout';
import { formatNumber } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { Book, Category, Paginated } from '@/types';
import { router } from '@inertiajs/react';
import { LayoutGrid, List, Search, SearchX, SlidersHorizontal, X } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';

interface Filters {
    q: string;
    category: string;
    available: boolean;
    sort: 'newest' | 'popular' | 'rating' | 'title';
    view: 'grid' | 'list';
}

interface Props {
    books: Paginated<Book>;
    categories: Category[];
    filters: Filters;
}

const SORTS: { value: Filters['sort']; label: string }[] = [
    { value: 'newest', label: 'Terbaru' },
    { value: 'popular', label: 'Terpopuler' },
    { value: 'rating', label: 'Rating tertinggi' },
    { value: 'title', label: 'Judul A–Z' },
];

function CategoryList({ categories, active, onPick }: { categories: Category[]; active: string; onPick: (slug: string) => void }) {
    const item = (slug: string, label: string, count?: number) => (
        <li key={slug || 'all'}>
            <button
                type="button"
                onClick={() => onPick(slug)}
                aria-pressed={active === slug}
                className={cn('flex min-h-11 w-full items-center justify-between gap-3 rounded-xl px-3 text-left text-sm transition-colors', active === slug ? 'bg-accent font-semibold text-accent-foreground' : 'hover:bg-secondary')}
            >
                <span>{label}</span>
                {count !== undefined && <span className="text-muted-foreground tabular">{count}</span>}
            </button>
        </li>
    );
    return <ul className="space-y-0.5">{[item('', 'Semua kategori'), ...categories.map((c) => item(c.slug, c.name, c.books_count))]}</ul>;
}

function AvailableToggle({ checked, onChange, id }: { checked: boolean; onChange: (v: boolean) => void; id: string }) {
    return (
        <div className="flex min-h-11 items-center gap-3 px-3">
            <Checkbox id={id} checked={checked} onCheckedChange={(v) => onChange(v === true)} className="size-5 rounded-md" />
            <Label htmlFor={id} className="text-sm font-normal">Hanya yang tersedia</Label>
        </div>
    );
}

export default function Catalog({ books, categories, filters }: Props) {
    const [q, setQ] = useState(filters.q);
    const [sheetOpen, setSheetOpen] = useState(false);
    const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

    const go = (patch: Partial<Filters>) => {
        const next = { ...filters, ...patch };
        const params: Record<string, string | number> = {};
        if (next.q) params.q = next.q;
        if (next.category) params.category = next.category;
        if (next.available) params.available = 1;
        if (next.sort !== 'newest') params.sort = next.sort;
        if (next.view !== 'grid') params.view = next.view;
        router.get('/katalog', params, { preserveState: true, preserveScroll: true, replace: true });
    };

    useEffect(() => {
        if (q === filters.q) return;
        timer.current = setTimeout(() => go({ q: q.trim() }), 350);
        return () => {
            if (timer.current) clearTimeout(timer.current);
        };
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [q]);

    const hasFilters = !!(filters.q || filters.category || filters.available);
    const reset = () => {
        setQ('');
        router.get('/katalog', {}, { preserveState: true, preserveScroll: true, replace: true });
    };
    const activeCategory = categories.find((c) => c.slug === filters.category);
    const activeCount = (filters.category ? 1 : 0) + (filters.available ? 1 : 0);
    const items = books.data;
    const total = books.meta.total;

    return (
        <PublicLayout>
            <Seo title={activeCategory ? `Katalog ${activeCategory.name}` : 'Katalog buku'} description="Telusuri koleksi buku perpustakaan. Filter berdasarkan kategori, ketersediaan, dan rating." />

            <div className="paper-bg">
            <div className="mx-auto max-w-6xl px-5 pt-8 pb-12 sm:px-8 sm:pt-12">
                <h1 className="large-title sm:text-5xl">Katalog</h1>
                <p className="mt-2 text-muted-foreground">Telusuri seluruh koleksi dan cek ketersediaan sebelum meminjam.</p>

                <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:items-center">
                    <form role="search" onSubmit={(e) => { e.preventDefault(); go({ q: q.trim() }); }} className="flex h-12 shrink-0 items-center gap-2 rounded-full sm:flex-1 border border-border/70 bg-surface pr-2 pl-4 shadow-card focus-within:ring-2 focus-within:ring-ring">
                        <Search className="size-5 shrink-0 text-muted-foreground" aria-hidden />
                        <label htmlFor="cat-q" className="sr-only">Cari buku</label>
                        <input id="cat-q" type="search" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Cari judul, penulis, atau ISBN" className="h-full min-w-0 flex-1 bg-transparent text-base outline-none placeholder:text-muted-foreground" />
                        {q && (
                            <button type="button" aria-label="Hapus pencarian" onClick={() => setQ('')} className="grid size-9 place-items-center rounded-full text-muted-foreground hover:bg-secondary">
                                <X className="size-4" aria-hidden />
                            </button>
                        )}
                    </form>

                    <div className="flex items-center gap-2">
                        <Sheet open={sheetOpen} onOpenChange={setSheetOpen}>
                            <SheetTrigger asChild>
                                <Button variant="secondary" className="h-12 flex-1 rounded-full px-5 sm:flex-none lg:hidden">
                                    <SlidersHorizontal aria-hidden />
                                    Filter{activeCount > 0 && <span className="tabular">({activeCount})</span>}
                                </Button>
                            </SheetTrigger>
                            <SheetContent side="bottom" className="max-h-[85dvh] overflow-y-auto rounded-t-3xl px-4 pb-8">
                                <SheetHeader className="px-2 text-left">
                                    <SheetTitle className="font-serif text-2xl font-semibold">Filter</SheetTitle>
                                    <SheetDescription>Saring koleksi berdasarkan kategori dan stok.</SheetDescription>
                                </SheetHeader>
                                <div className="mt-4">
                                    <AvailableToggle id="avail-m" checked={filters.available} onChange={(v) => go({ available: v })} />
                                    <h3 className="mt-4 mb-1 px-3 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Kategori</h3>
                                    <CategoryList categories={categories} active={filters.category} onPick={(slug) => { go({ category: slug }); setSheetOpen(false); }} />
                                </div>
                            </SheetContent>
                        </Sheet>

                        <Select value={filters.sort} onValueChange={(v) => go({ sort: v as Filters['sort'] })}>
                            <SelectTrigger aria-label="Urutkan" className="h-12 w-auto min-w-40 flex-1 rounded-full bg-surface px-4 sm:flex-none">
                                <SelectValue />
                            </SelectTrigger>
                            <SelectContent>
                                {SORTS.map((s) => (
                                    <SelectItem key={s.value} value={s.value}>{s.label}</SelectItem>
                                ))}
                            </SelectContent>
                        </Select>

                        <div role="group" aria-label="Tampilan" className="hidden rounded-full bg-surface p-1 sm:flex">
                            {([['grid', LayoutGrid, 'Tampilan grid'], ['list', List, 'Tampilan daftar']] as const).map(([v, Icon, label]) => (
                                <button key={v} type="button" aria-label={label} aria-pressed={filters.view === v} onClick={() => go({ view: v })} className={cn('grid size-10 place-items-center rounded-full transition-colors', filters.view === v ? 'bg-background shadow-sm' : 'text-muted-foreground')}>
                                    <Icon className="size-4" aria-hidden />
                                </button>
                            ))}
                        </div>
                    </div>
                </div>

                <div className="mt-8 grid gap-10 lg:grid-cols-[220px_minmax(0,1fr)]">
                    <aside className="hidden self-start rounded-2xl border border-border/70 bg-surface p-3 shadow-card lg:sticky lg:top-24 lg:block" aria-label="Filter">
                        <AvailableToggle id="avail-d" checked={filters.available} onChange={(v) => go({ available: v })} />
                        <h2 className="mt-5 mb-1 px-3 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Kategori</h2>
                        <CategoryList categories={categories} active={filters.category} onPick={(slug) => go({ category: slug })} />
                    </aside>

                    <section aria-live="polite">
                        <div className="mb-5 flex flex-wrap items-center justify-between gap-2">
                            <p className="text-sm text-muted-foreground">
                                <span className="font-semibold text-foreground tabular">{formatNumber(total)}</span> buku
                                {activeCategory && <> di <span className="font-medium text-foreground">{activeCategory.name}</span></>}
                                {filters.q && <> untuk &ldquo;{filters.q}&rdquo;</>}
                            </p>
                            {hasFilters && (
                                <Button variant="ghost" onClick={reset} className="h-11 rounded-full px-4 text-primary">
                                    Atur ulang filter
                                </Button>
                            )}
                        </div>

                        {items.length === 0 ? (
                            <EmptyState
                                icon={SearchX}
                                title="Buku tidak ditemukan"
                                description="Coba kata kunci lain, periksa ejaan, atau hapus filter yang aktif."
                                action={hasFilters ? <Button onClick={reset} className="h-11 rounded-full px-6">Atur ulang filter</Button> : undefined}
                            />
                        ) : filters.view === 'list' ? (
                            <ul className="space-y-3">
                                {items.map((b) => (
                                    <li key={b.id}>
                                        <BookRow book={b} />
                                    </li>
                                ))}
                            </ul>
                        ) : (
                            <BookGrid books={items} />
                        )}

                        <Pagination links={books.meta.links} className="mt-12" />
                    </section>
                </div>
            </div>
            </div>
        </PublicLayout>
    );
}
