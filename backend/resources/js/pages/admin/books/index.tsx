import { ConfirmDialog, DataTable, DIALOG_CLASS, ErrorText, SearchInput, SelectField, TAP, useListFilters, type Column } from '@/components/admin/common';
import { BookCover } from '@/components/library/book-cover';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Label } from '@/components/ui/label';
import AdminLayout from '@/layouts/admin-layout';
import { formatNumber } from '@/lib/format';
import type { Book, Paginated } from '@/types';
import { Link, router } from '@inertiajs/react';
import { Download, LibraryBig, Pencil, Plus, RotateCcw, Trash2, Upload } from 'lucide-react';
import { useState } from 'react';

interface Props {
    books: Paginated<Book>;
    filters: { q: string; category: string; trashed: boolean };
    categories: { name: string; slug: string }[];
}

function Stock({ book }: { book: Book }) {
    return (
        <span className="tabular">
            <span className={book.copies_available === 0 ? 'text-destructive' : 'font-medium'}>{book.copies_available ?? 0}</span>
            <span className="text-muted-foreground"> / {book.copies_total ?? 0}</span>
        </span>
    );
}

export default function BooksIndex({ books, filters, categories }: Props) {
    const [f, setF] = useListFilters('/admin/buku', { q: filters.q, category: filters.category, trashed: filters.trashed });
    const [archiveTarget, setArchiveTarget] = useState<Book | null>(null);
    const [importOpen, setImportOpen] = useState(false);
    const [file, setFile] = useState<File | null>(null);
    const [busy, setBusy] = useState(false);
    const [importError, setImportError] = useState<string | undefined>();

    const archive = () => {
        if (!archiveTarget) return;
        router.delete(route('admin.books.destroy', archiveTarget.slug), {
            preserveScroll: true,
            onStart: () => setBusy(true),
            onFinish: () => setBusy(false),
            onSuccess: () => setArchiveTarget(null),
        });
    };
    const restore = (b: Book) => router.post(route('admin.books.restore', b.id), {}, { preserveScroll: true });
    const submitImport = () => {
        if (!file) return;
        router.post(route('admin.books.import'), { file }, {
            forceFormData: true,
            preserveScroll: true,
            onStart: () => {
                setBusy(true);
                setImportError(undefined);
            },
            onFinish: () => setBusy(false),
            onError: (e) => setImportError(e.file),
            onSuccess: () => {
                setImportOpen(false);
                setFile(null);
            },
        });
    };

    const rowActions = (b: Book) =>
        f.trashed ? (
            <Button size="sm" variant="outline" className={TAP} onClick={() => restore(b)}>
                <RotateCcw aria-hidden /> Pulihkan
            </Button>
        ) : (
            <div className="flex items-center gap-1">
                <Button asChild size="sm" variant="outline" className={TAP}>
                    <Link href={route('admin.books.edit', b.slug)}>
                        <Pencil aria-hidden /> Ubah
                    </Link>
                </Button>
                <Button size="icon" variant="ghost" className="size-11 text-destructive md:size-9" aria-label={`Arsipkan ${b.title}`} onClick={() => setArchiveTarget(b)}>
                    <Trash2 aria-hidden />
                </Button>
            </div>
        );

    const columns: Column<Book>[] = [
        {
            key: 'title',
            header: 'Buku',
            cell: (b) => (
                <div className="flex items-center gap-3">
                    <BookCover src={b.cover_url} title={b.title} className="w-8 shrink-0 rounded-md" />
                    <div className="min-w-0">
                        <p className="line-clamp-1 font-medium">{b.title}</p>
                        <p className="line-clamp-1 text-xs text-muted-foreground">{b.author}</p>
                    </div>
                </div>
            ),
        },
        { key: 'isbn', header: 'ISBN', cell: (b) => <span className="tabular text-muted-foreground">{b.isbn ?? '—'}</span> },
        { key: 'stock', header: 'Stok', align: 'right', cell: (b) => <Stock book={b} /> },
        { key: 'loans', header: 'Dipinjam', align: 'right', cell: (b) => formatNumber(b.loans_count) },
        { key: 'act', header: '', align: 'right', cell: rowActions },
    ];

    return (
        <AdminLayout
            title="Buku & stok"
            description="Kelola katalog, eksemplar, dan impor data."
            actions={
                <>
                    <Button variant="outline" size="sm" className={TAP} onClick={() => setImportOpen(true)}>
                        <Upload aria-hidden /> Impor CSV
                    </Button>
                    <Button asChild variant="outline" size="sm" className={TAP}>
                        <a href={route('admin.books.export')}>
                            <Download aria-hidden /> Ekspor CSV
                        </a>
                    </Button>
                    <Button asChild size="sm" className={TAP}>
                        <Link href={route('admin.books.create')}>
                            <Plus aria-hidden /> Tambah buku
                        </Link>
                    </Button>
                </>
            }
        >
            <div className="space-y-4">
                <div className="flex flex-col gap-2 md:flex-row md:items-center">
                    <SearchInput value={f.q} onChange={(v) => setF('q', v, true)} placeholder="Cari judul, penulis, atau ISBN…" label="Cari buku" />
                    <SelectField aria-label="Filter kategori" value={f.category} onChange={(e) => setF('category', e.target.value)} className="md:w-48">
                        <option value="">Semua kategori</option>
                        {categories.map((c) => (
                            <option key={c.slug} value={c.slug}>
                                {c.name}
                            </option>
                        ))}
                    </SelectField>
                    <label className="flex h-11 cursor-pointer items-center gap-2 text-sm md:h-9">
                        <input type="checkbox" className="size-4 accent-[var(--primary)]" checked={f.trashed} onChange={(e) => setF('trashed', e.target.checked)} />
                        Arsip
                    </label>
                </div>

                <DataTable
                    rows={books.data}
                    rowKey={(b) => b.id}
                    columns={columns}
                    empty={
                        <EmptyState
                            icon={LibraryBig}
                            title={f.trashed ? 'Arsip kosong' : 'Tidak ada buku'}
                            description={f.trashed ? 'Buku yang diarsipkan akan muncul di sini dan bisa dipulihkan.' : 'Tambah buku pertama atau ubah filter pencarian.'}
                        />
                    }
                    card={(b) => (
                        <div className="space-y-3">
                            <div className="flex gap-3">
                                <BookCover src={b.cover_url} title={b.title} className="w-12 shrink-0" />
                                <div className="min-w-0">
                                    <p className="line-clamp-2 text-sm font-medium">{b.title}</p>
                                    <p className="line-clamp-1 text-xs text-muted-foreground">{b.author}</p>
                                    <p className="mt-1 text-xs text-muted-foreground tabular">{b.isbn ?? 'Tanpa ISBN'}</p>
                                </div>
                            </div>
                            <div className="flex items-center justify-between text-xs">
                                <span className="text-muted-foreground">
                                    Stok <Stock book={b} />
                                </span>
                                <span className="text-muted-foreground tabular">{formatNumber(b.loans_count)} peminjaman</span>
                            </div>
                            {rowActions(b)}
                        </div>
                    )}
                />
                <Pagination links={books.meta.links} className="pt-2" />
            </div>

            <ConfirmDialog
                open={archiveTarget !== null}
                onOpenChange={(o) => !o && setArchiveTarget(null)}
                title="Arsipkan buku ini?"
                description={`"${archiveTarget?.title}" disembunyikan dari katalog. Riwayat pinjam tetap tersimpan dan buku bisa dipulihkan kapan saja.`}
                confirmLabel="Arsipkan"
                destructive
                processing={busy}
                onConfirm={archive}
            />

            <Dialog open={importOpen} onOpenChange={setImportOpen}>
                <DialogContent className={DIALOG_CLASS}>
                    <DialogHeader>
                        <DialogTitle>Impor buku dari CSV</DialogTitle>
                        <DialogDescription>Baris dengan ISBN yang sudah ada dilewati. Maksimal 2 MB.</DialogDescription>
                    </DialogHeader>
                    <div className="space-y-3 text-sm">
                        <p className="text-muted-foreground">Kolom yang dibaca (baris pertama sebagai header):</p>
                        <code className="block rounded-lg bg-secondary px-3 py-2 text-xs break-words">title, authors, isbn, publisher, published_year, pages, categories, copies, description</code>
                        <p className="text-xs text-muted-foreground">Pisahkan beberapa penulis atau kategori dengan titik koma (;). Template: ekspor CSV dulu lalu ubah isinya.</p>
                        <div className="grid gap-1.5">
                            <Label htmlFor="import-file">Berkas CSV</Label>
                            <input
                                id="import-file"
                                type="file"
                                accept=".csv,text/csv,text/plain"
                                onChange={(e) => setFile(e.target.files?.[0] ?? null)}
                                className="block w-full text-sm file:mr-3 file:h-10 file:rounded-lg file:border-0 file:bg-secondary file:px-4 file:text-sm file:font-medium"
                            />
                            <ErrorText message={importError} />
                        </div>
                    </div>
                    <DialogFooter className="gap-2 sm:gap-0">
                        <Button variant="outline" className={TAP} onClick={() => setImportOpen(false)}>
                            Batal
                        </Button>
                        <Button className={TAP} disabled={!file || busy} onClick={submitImport}>
                            {busy ? 'Mengimpor…' : 'Impor'}
                        </Button>
                    </DialogFooter>
                </DialogContent>
            </Dialog>
        </AdminLayout>
    );
}
