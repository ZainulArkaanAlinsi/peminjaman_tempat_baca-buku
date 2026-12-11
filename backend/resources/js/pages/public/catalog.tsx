import { BookRow } from '@/components/library/book-card';
import { EmptyState } from '@/components/library/empty-state';
import { Chip, SearchField } from '@/components/library/kit';
import { Pagination } from '@/components/library/pagination';
import { Seo } from '@/components/library/seo';
import { BookGrid } from '@/components/public/section';
import { Button } from '@/components/ui/button';
import { Skeleton } from '@/components/ui/skeleton';
import { Checkbox } from '@/components/ui/checkbox';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle, SheetTrigger } from '@/components/ui/sheet';
import PublicLayout from '@/layouts/public-layout';
import { formatNumber } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { Book, Category, Paginated } from '@/types';
import { router } from '@inertiajs/react';
import { LayoutGrid, List, SearchX, SlidersHorizontal } from 'lucide-react';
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

function CatalogSkeleton() {
    return (
        <ul className="grid grid-cols-2 gap-x-4 gap-y-7 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5" aria-hidden>
            {Array.from({ length: 8 }).map((_, i) => (
                <li key={i} className="space-y-3">
                    <Skeleton className="aspect-[2/3] w-full rounded-[6px]" />
                    <Skeleton className="h-4 w-4/5" />
                    <Skeleton className="h-3 w-1/2" />
                </li>
            ))}
        </ul>
    );
}

export default function Catalog({ books, categories, filters }: Props) {
    const [q, setQ] = useState(filters.q);
    const [sheetOpen, setSheetOpen] = useState(false);
    const [loading, setLoading] = useState(false);
    const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

    const go = (patch: Partial<Filters>) => {
        const next = { ...filters, ...patch };
        const params: Record<string, string | number> = {};
        if (next.q) params.q = next.q;
        if (next.category) params.category = next.category;
        if (next.available) params.available = 1;
        if (next.sort !== 'newest') params.sort = next.sort;
        if (next.view !== 'grid') params.view = next.view;
        router.get('/katalog', params, { preserveState: true, preserveScroll: true, replace: true, onStart: () => setLoading(true), onFinish: () => setLoading(false) });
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
        router.get('/katalog', {}, { preserveState: true, preserveScroll: true, replace: true, onStart: () => setLoading(true), onFinish: () => setLoading(false) });
    };
    const activeCategory = categories.find((c) => c.slug === filters.category);
    const activeCount = (filters.category ? 1 : 0) + (filters.available ? 1 : 0);
    const items = books.data;
    const total = books.meta.total;

    return (
        <PublicLayout>
            <Seo title={activeCategory ? `Katalog ${activeCategory.name}` : 'Katalog buku'} description="Telusuri koleksi buku perpustakaan. Filter berdasarkan kategori, ketersediaan, dan rating." />

            <div className="mx-auto max-w-6xl px-5 pt-5 pb-8 sm:px-8 sm:pt-10">
                <h1 className="large-title sm:text-[40px] sm:leading-[48px]">Katalog</h1>
                <p className="mt-1 text-sm text-muted-foreground sm:text-base">Telusuri seluruh koleksi dan cek ketersediaan sebelum meminjam.</p>

                <div className="mt-4 flex flex-col gap-3 sm:mt-6">
                    <SearchField
                        id="cat-q"
                        value={q}
                        onChange={setQ}
                        onClear={() => setQ('')}
                        onSubmit={(e) => {
                            e.preventDefault();
                            go({ q: q.trim() });
                        }}
                    />

                    <ul className="scrollbar-none -mx-5 flex gap-2 overflow-x-auto px-5 py-1 sm:-mx-8 sm:px-8 lg:hidden" aria-label="Kategori">
                        <li className="shrink-0"><Chip active={!filters.category} onClick={() => go({ category: '' })}>Semua</Chip></li>
                        {categories.map((c) => (
                            <li key={c.slug} className="shrink-0">
                                <Chip active={filters.category === c.slug} onClick={() => go({ category: c.slug })}>{c.name}</Chip>
                            </li>
                        ))}
                    </ul>

                    <div className="flex items-center gap-2">
                        <Sheet open={sheetOpen} onOpenChange={setSheetOpen}>
                            <SheetTrigger asChild>
                                <Button variant="outline" className="h-11 flex-1 px-5 sm:flex-none lg:hidden">
                                    <SlidersHorizontal aria-hidden />
                                    Filter{activeCount > 0 && <span className="grid size-5 place-items-center rounded-full bg-primary text-xs text-primary-foreground tabular">{activeCount}</span>}
                                </Button>
                            </SheetTrigger>
                            <SheetContent side="bottom" className="max-h-[85dvh] overflow-y-auto px-4">
                                <SheetHeader className="px-2 text-left">
                                    <SheetTitle className="font-serif text-[21px] leading-[26px] font-semibold">Filter</SheetTitle>
                                    <SheetDescription>Saring koleksi berdasarkan kategori dan stok.</SheetDescription>
                                </SheetHeader>
                                <div className="mt-4">
                                    <AvailableToggle id="avail-m" checked={filters.available} onChange={(v) => go({ available: v })} />
                                    <h3 className="eyebrow mt-4 mb-1 px-3 text-muted-foreground">Kategori</h3>
                                    <CategoryList categories={categories} active={filters.category} onPick={(slug) => go({ category: slug })} />
                                </div>
                                <div className="sticky bottom-0 -mx-4 mt-4 flex gap-2 bg-surface px-4 pt-3">
                                    {hasFilters && (
                                        <Button variant="outline" className="h-12 flex-1" onClick={() => { reset(); setSheetOpen(false); }}>
                                            Atur ulang
                                        </Button>
                                    )}
                                    <Button className="h-12 flex-[2]" onClick={() => setSheetOpen(false)}>
                                        Tampilkan <span className="tabular">{formatNumber(total)}</span> buku
                                    </Button>
                                </div>
                            </SheetContent>
                        </Sheet>

                        <Select value={filters.sort} onValueChange={(v) => go({ sort: v as Filters['sort'] })}>
                            <SelectTrigger aria-label="Urutkan" className="h-11 w-auto min-w-40 flex-1 rounded-full px-4 font-semibold sm:flex-none">
                                <SelectValue />
                            </SelectTrigger>
                            <SelectContent>
                                {SORTS.map((s) => (
                                    <SelectItem key={s.value} value={s.value}>{s.label}</SelectItem>
                                ))}
                            </SelectContent>
                        </Select>

                        <div role="group" aria-label="Tampilan" className="ml-auto hidden rounded-full bg-secondary p-1 sm:flex">
                            {([['grid', LayoutGrid, 'Tampilan grid'], ['list', List, 'Tampilan daftar']] as const).map(([v, Icon, label]) => (
                                <button key={v} type="button" aria-label={label} aria-pressed={filters.view === v} onClick={() => go({ view: v })} className={cn('grid size-11 place-items-center rounded-full transition-colors', filters.view === v ? 'bg-surface shadow-card' : 'text-muted-foreground')}>
                                    <Icon className="size-4" aria-hidden />
                                </button>
                            ))}
                        </div>
                    </div>
                </div>

                <div className="mt-6 grid gap-10 lg:grid-cols-[220px_minmax(0,1fr)]">
                    <aside className="hidden self-start rounded-2xl bg-surface p-3 shadow-card lg:sticky lg:top-24 lg:block" aria-label="Filter">
                        <AvailableToggle id="avail-d" checked={filters.available} onChange={(v) => go({ available: v })} />
                        <h2 className="eyebrow mt-5 mb-1 px-3 text-muted-foreground">Kategori</h2>
                        <CategoryList categories={categories} active={filters.category} onPick={(slug) => go({ category: slug })} />
                    </aside>

                    <section aria-live="polite" aria-busy={loading}>
                        <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
                            <p className="text-sm text-muted-foreground">
                                <span className="font-semibold text-foreground tabular">{formatNumber(total)}</span> buku
                                {activeCategory && <> di <span className="font-medium text-foreground">{activeCategory.name}</span></>}
                                {filters.q && <> untuk &ldquo;{filters.q}&rdquo;</>}
                            </p>
                            {hasFilters && (
                                <Button variant="ghost" onClick={reset} className="h-11 px-4 text-primary">
                                    Atur ulang filter
                                </Button>
                            )}
                        </div>

                        {loading ? (
                            <CatalogSkeleton />
                        ) : items.length === 0 ? (
                            <EmptyState
                                icon={SearchX}
                                title="Buku tidak ditemukan"
                                description="Coba kata kunci lain, periksa ejaan, atau hapus filter yang aktif."
                                action={hasFilters ? <Button onClick={reset} className="h-11 px-6">Atur ulang filter</Button> : undefined}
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

                        <Pagination links={books.meta.links} className="mt-10" />
                    </section>
                </div>
            </div>
        </PublicLayout>
    );
}
