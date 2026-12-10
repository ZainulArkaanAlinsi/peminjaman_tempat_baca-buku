import { ConfirmDialog, DataTable, DIALOG_CLASS, ErrorText, Panel, SelectField, TAP, type Column } from '@/components/admin/common';
import { BookCover } from '@/components/library/book-cover';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import AdminLayout from '@/layouts/admin-layout';
import { cn } from '@/lib/utils';
import { Link, router, useForm } from '@inertiajs/react';
import { ArrowUpRight, Pencil, Plus, Trash2, X } from 'lucide-react';
import { useEffect, useMemo, useState, type FormEvent, type ReactNode } from 'react';

interface BookData {
    id: number;
    slug: string;
    title: string;
    subtitle: string | null;
    isbn: string | null;
    published_year: number | null;
    pages: number | null;
    language: string;
    description: string | null;
    is_featured: boolean;
    cover_url: string | null;
    authors: string[];
    categories: number[];
    publisher: string | null;
}
interface Copy {
    id: number;
    code: string;
    status: 'available' | 'on_loan' | 'maintenance' | 'lost';
    status_label: string;
    shelf: string | null;
    notes: string | null;
}
interface Props {
    book: BookData | null;
    copies: Copy[];
    categories: { id: number; name: string }[];
    authors: string[];
    publishers: string[];
}

const TEXTAREA = 'w-full rounded-md border border-input bg-background px-3 py-2 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden';

function Field({ label, htmlFor, error, hint, children }: { label: string; htmlFor: string; error?: string; hint?: string; children: ReactNode }) {
    return (
        <div className="grid gap-1.5">
            <Label htmlFor={htmlFor}>{label}</Label>
            {children}
            {hint && !error && <p className="text-xs text-muted-foreground">{hint}</p>}
            <ErrorText message={error} />
        </div>
    );
}

function AuthorTags({ value, onChange, suggestions, error }: { value: string[]; onChange: (v: string[]) => void; suggestions: string[]; error?: string }) {
    const [draft, setDraft] = useState('');
    const add = () => {
        const name = draft.trim();
        if (name && !value.some((v) => v.toLowerCase() === name.toLowerCase())) onChange([...value, name]);
        setDraft('');
    };
    return (
        <Field label="Penulis" htmlFor="author-input" error={error} hint="Ketik nama lalu tekan Enter atau Tambah. Maksimal 5 penulis.">
            {value.length > 0 && (
                <ul className="flex flex-wrap gap-2">
                    {value.map((a) => (
                        <li key={a} className="flex items-center gap-1 rounded-full bg-secondary py-1 pr-1 pl-3 text-sm">
                            {a}
                            <button type="button" aria-label={`Hapus penulis ${a}`} onClick={() => onChange(value.filter((v) => v !== a))} className="grid size-8 place-items-center rounded-full hover:bg-background">
                                <X className="size-3.5" aria-hidden />
                            </button>
                        </li>
                    ))}
                </ul>
            )}
            <div className="flex gap-2">
                <Input
                    id="author-input"
                    list="author-options"
                    value={draft}
                    onChange={(e) => setDraft(e.target.value)}
                    onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                            e.preventDefault();
                            add();
                        }
                    }}
                    className="h-11 md:h-10"
                    placeholder="Nama penulis"
                />
                <Button type="button" variant="outline" className="h-11 md:h-10" onClick={add} disabled={!draft.trim() || value.length >= 5}>
                    Tambah
                </Button>
            </div>
            <datalist id="author-options">
                {suggestions.map((a) => (
                    <option key={a} value={a} />
                ))}
            </datalist>
        </Field>
    );
}

function CopyButtons({ copy, onEdit, onDelete }: { copy: Copy; onEdit: (c: Copy) => void; onDelete: (c: Copy) => void }) {
    return (
        <div className="flex items-center justify-end gap-1">
            <Button size="sm" variant="outline" className={TAP} disabled={copy.status === 'on_loan'} onClick={() => onEdit(copy)}>
                <Pencil aria-hidden /> Ubah
            </Button>
            <Button size="icon" variant="ghost" className="size-11 text-destructive md:size-9" aria-label={`Hapus eksemplar ${copy.code}`} disabled={copy.status === 'on_loan'} onClick={() => onDelete(copy)}>
                <Trash2 aria-hidden />
            </Button>
        </div>
    );
}

function CopiesPanel({ book, copies }: { book: BookData; copies: Copy[] }) {
    const [edit, setEdit] = useState<Copy | null>(null);
    const [del, setDel] = useState<Copy | null>(null);
    const [busy, setBusy] = useState(false);
    const editForm = useForm({ status: 'available', shelf: '', notes: '' });
    const addForm = useForm({ count: '1', shelf: '' });

    const openEdit = (c: Copy) => {
        editForm.clearErrors();
        editForm.setData({ status: c.status, shelf: c.shelf ?? '', notes: c.notes ?? '' });
        setEdit(c);
    };
    const saveEdit = (e: FormEvent) => {
        e.preventDefault();
        if (!edit) return;
        editForm.patch(route('admin.copies.update', edit.id), { preserveScroll: true, onSuccess: () => setEdit(null) });
    };
    const remove = () => {
        if (!del) return;
        router.delete(route('admin.copies.destroy', del.id), { preserveScroll: true, onStart: () => setBusy(true), onFinish: () => setBusy(false), onSuccess: () => setDel(null) });
    };
    const add = (e: FormEvent) => {
        e.preventDefault();
        addForm.post(route('admin.books.copies.store', book.slug), { preserveScroll: true, onSuccess: () => addForm.reset('shelf') });
    };

    const columns: Column<Copy>[] = [
        { key: 'code', header: 'Kode', cell: (c) => <span className="font-medium tabular">{c.code}</span> },
        { key: 'status', header: 'Status', cell: (c) => c.status_label },
        { key: 'shelf', header: 'Rak', cell: (c) => c.shelf ?? '—' },
        { key: 'notes', header: 'Catatan', cell: (c) => <span className="line-clamp-1 max-w-56 text-muted-foreground">{c.notes ?? '—'}</span> },
        { key: 'act', header: '', align: 'right', cell: (c) => <CopyButtons copy={c} onEdit={openEdit} onDelete={setDel} /> },
    ];

    return (
        <Panel title="Eksemplar" description={`${copies.length} eksemplar terdaftar`}>
            <div className="space-y-4">
                <DataTable
                    rows={copies}
                    rowKey={(c) => c.id}
                    columns={columns}
                    empty={<p className="rounded-xl border border-dashed border-border py-8 text-center text-sm text-muted-foreground">Belum ada eksemplar. Tambahkan di bawah supaya buku bisa dipinjam.</p>}
                    card={(c) => (
                        <div className="space-y-2">
                            <div className="flex items-center justify-between">
                                <span className="text-sm font-medium tabular">{c.code}</span>
                                <span className="text-xs text-muted-foreground">{c.status_label}</span>
                            </div>
                            <p className="text-xs text-muted-foreground">
                                Rak: {c.shelf ?? '—'}
                                {c.notes && ` · ${c.notes}`}
                            </p>
                            <CopyButtons copy={c} onEdit={openEdit} onDelete={setDel} />
                        </div>
                    )}
                />
                <form onSubmit={add} className="flex flex-col gap-3 border-t border-border pt-4 sm:flex-row sm:items-end">
                    <Field label="Jumlah" htmlFor="copy-count" error={addForm.errors.count}>
                        <Input id="copy-count" type="number" min={1} max={50} inputMode="numeric" value={addForm.data.count} onChange={(e) => addForm.setData('count', e.target.value)} className="h-11 w-full sm:w-24 md:h-10" />
                    </Field>
                    <Field label="Rak (opsional)" htmlFor="copy-shelf" error={addForm.errors.shelf}>
                        <Input id="copy-shelf" value={addForm.data.shelf} onChange={(e) => addForm.setData('shelf', e.target.value)} className="h-11 md:h-10" placeholder="A-02" />
                    </Field>
                    <Button type="submit" disabled={addForm.processing} className="h-11 md:h-10">
                        <Plus aria-hidden /> Tambah eksemplar
                    </Button>
                </form>
            </div>

            <Dialog open={edit !== null} onOpenChange={(o) => !o && setEdit(null)}>
                <DialogContent className={DIALOG_CLASS}>
                    <form onSubmit={saveEdit} className="grid gap-4">
                        <DialogHeader>
                            <DialogTitle>Ubah eksemplar {edit?.code}</DialogTitle>
                            <DialogDescription>Eksemplar yang sedang dipinjam tidak bisa diubah.</DialogDescription>
                        </DialogHeader>
                        <Field label="Status" htmlFor="copy-status" error={editForm.errors.status}>
                            <SelectField id="copy-status" value={editForm.data.status} onChange={(e) => editForm.setData('status', e.target.value)}>
                                <option value="available">Tersedia</option>
                                <option value="maintenance">Perawatan</option>
                                <option value="lost">Hilang</option>
                            </SelectField>
                        </Field>
                        <Field label="Rak" htmlFor="copy-edit-shelf" error={editForm.errors.shelf}>
                            <Input id="copy-edit-shelf" value={editForm.data.shelf} onChange={(e) => editForm.setData('shelf', e.target.value)} className="h-11 md:h-10" />
                        </Field>
                        <Field label="Catatan" htmlFor="copy-notes" error={editForm.errors.notes}>
                            <textarea id="copy-notes" rows={3} maxLength={500} value={editForm.data.notes} onChange={(e) => editForm.setData('notes', e.target.value)} className={TEXTAREA} />
                        </Field>
                        <DialogFooter className="gap-2 sm:gap-0">
                            <Button type="button" variant="outline" className={TAP} onClick={() => setEdit(null)}>
                                Batal
                            </Button>
                            <Button type="submit" className={TAP} disabled={editForm.processing}>
                                Simpan
                            </Button>
                        </DialogFooter>
                    </form>
                </DialogContent>
            </Dialog>
            <ConfirmDialog
                open={del !== null}
                onOpenChange={(o) => !o && setDel(null)}
                title={`Hapus eksemplar ${del?.code ?? ''}?`}
                description="Jika eksemplar punya riwayat pinjam, statusnya diubah menjadi hilang agar riwayat tetap utuh."
                confirmLabel="Hapus"
                destructive
                processing={busy}
                onConfirm={remove}
            />
        </Panel>
    );
}

export default function BookForm({ book, copies, categories, authors, publishers }: Props) {
    const form = useForm<{
        title: string;
        subtitle: string;
        isbn: string;
        published_year: string;
        pages: string;
        language: string;
        description: string;
        is_featured: boolean;
        authors: string[];
        publisher: string;
        categories: number[];
        cover: File | null;
        initial_copies: string;
    }>({
        title: book?.title ?? '',
        subtitle: book?.subtitle ?? '',
        isbn: book?.isbn ?? '',
        published_year: book?.published_year?.toString() ?? '',
        pages: book?.pages?.toString() ?? '',
        language: book?.language ?? 'id',
        description: book?.description ?? '',
        is_featured: book?.is_featured ?? false,
        authors: book?.authors ?? [],
        publisher: book?.publisher ?? '',
        categories: book?.categories ?? [],
        cover: null,
        initial_copies: '1',
    });
    const { data, setData, errors, processing } = form;
    const err = errors as Record<string, string | undefined>;

    const preview = useMemo(() => (data.cover ? URL.createObjectURL(data.cover) : null), [data.cover]);
    useEffect(
        () => () => {
            if (preview) URL.revokeObjectURL(preview);
        },
        [preview],
    );

    const submit = (e: FormEvent) => {
        e.preventDefault();
        if (book) form.post(route('admin.books.update', book.slug), { forceFormData: true, preserveScroll: true });
        else form.post(route('admin.books.store'), { forceFormData: true });
    };

    const toggleCategory = (id: number) => setData('categories', data.categories.includes(id) ? data.categories.filter((c) => c !== id) : [...data.categories, id]);

    return (
        <AdminLayout
            title={book ? 'Ubah buku' : 'Tambah buku'}
            description={book ? book.title : 'Isi data buku, lalu tambahkan eksemplar fisiknya.'}
            actions={
                <>
                    <Button asChild variant="ghost" size="sm" className={TAP}>
                        <Link href={route('admin.books.index')}>Kembali</Link>
                    </Button>
                    {book && (
                        <Button asChild variant="outline" size="sm" className={TAP}>
                            <Link href={route('books.show', book.slug)}>
                                Lihat di situs <ArrowUpRight aria-hidden />
                            </Link>
                        </Button>
                    )}
                </>
            }
        >
            <div className="space-y-6">
                <form onSubmit={submit} className="space-y-6" noValidate>
                    <Panel title="Informasi buku">
                        <div className="grid gap-4 md:grid-cols-2">
                            <div className="md:col-span-2">
                                <Field label="Judul" htmlFor="title" error={errors.title}>
                                    <Input id="title" value={data.title} onChange={(e) => setData('title', e.target.value)} required className="h-11 md:h-10" />
                                </Field>
                            </div>
                            <div className="md:col-span-2">
                                <Field label="Subjudul" htmlFor="subtitle" error={errors.subtitle}>
                                    <Input id="subtitle" value={data.subtitle} onChange={(e) => setData('subtitle', e.target.value)} className="h-11 md:h-10" />
                                </Field>
                            </div>
                            <div className="md:col-span-2">
                                <AuthorTags value={data.authors} onChange={(v) => setData('authors', v)} suggestions={authors} error={err['authors'] ?? err['authors.0']} />
                            </div>
                            <Field label="Penerbit" htmlFor="publisher" error={errors.publisher}>
                                <Input id="publisher" list="publisher-options" value={data.publisher} onChange={(e) => setData('publisher', e.target.value)} className="h-11 md:h-10" />
                                <datalist id="publisher-options">
                                    {publishers.map((p) => (
                                        <option key={p} value={p} />
                                    ))}
                                </datalist>
                            </Field>
                            <Field label="ISBN" htmlFor="isbn" error={errors.isbn} hint="10 sampai 17 karakter: angka, X, atau tanda hubung.">
                                <Input id="isbn" value={data.isbn} onChange={(e) => setData('isbn', e.target.value)} className="h-11 tabular md:h-10" />
                            </Field>
                            <Field label="Tahun terbit" htmlFor="year" error={errors.published_year}>
                                <Input id="year" type="number" inputMode="numeric" value={data.published_year} onChange={(e) => setData('published_year', e.target.value)} className="h-11 md:h-10" />
                            </Field>
                            <Field label="Jumlah halaman" htmlFor="pages" error={errors.pages}>
                                <Input id="pages" type="number" inputMode="numeric" value={data.pages} onChange={(e) => setData('pages', e.target.value)} className="h-11 md:h-10" />
                            </Field>
                            <Field label="Bahasa (kode)" htmlFor="language" error={errors.language} hint="Contoh: id, en.">
                                <Input id="language" value={data.language} onChange={(e) => setData('language', e.target.value)} required maxLength={10} className="h-11 md:h-10" />
                            </Field>
                            <div className="md:col-span-2">
                                <Field label="Deskripsi" htmlFor="description" error={errors.description}>
                                    <textarea id="description" rows={5} value={data.description} onChange={(e) => setData('description', e.target.value)} className={TEXTAREA} />
                                </Field>
                            </div>
                        </div>
                    </Panel>

                    <Panel title="Kategori">
                        {categories.length === 0 ? (
                            <p className="text-sm text-muted-foreground">
                                Belum ada kategori.{' '}
                                <Link href="/admin/data/kategori" className="text-primary underline">
                                    Buat kategori dulu
                                </Link>
                                .
                            </p>
                        ) : (
                            <fieldset>
                                <legend className="sr-only">Pilih kategori</legend>
                                <div className="flex flex-wrap gap-2">
                                    {categories.map((c) => {
                                        const on = data.categories.includes(c.id);
                                        return (
                                            <label key={c.id} className={cn('flex h-11 cursor-pointer items-center gap-2 rounded-full border px-4 text-sm transition-colors has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-ring md:h-9', on ? 'border-primary bg-primary/10 font-medium text-primary' : 'border-border hover:bg-secondary')}>
                                                <input type="checkbox" className="sr-only" checked={on} onChange={() => toggleCategory(c.id)} />
                                                {c.name}
                                            </label>
                                        );
                                    })}
                                </div>
                            </fieldset>
                        )}
                        <ErrorText message={err['categories'] ?? err['categories.0']} />
                    </Panel>

                    <Panel title="Sampul & tampilan">
                        <div className="flex flex-col gap-4 sm:flex-row">
                            <BookCover src={preview ?? book?.cover_url} title={data.title || 'Sampul'} className="w-28 shrink-0" />
                            <div className="grid flex-1 gap-4">
                                <Field label="Unggah sampul" htmlFor="cover" error={errors.cover} hint="JPG, PNG, atau WebP. Maksimal 2 MB, minimal 200×280 px.">
                                    <input id="cover" type="file" accept="image/jpeg,image/png,image/webp" onChange={(e) => setData('cover', e.target.files?.[0] ?? null)} className="block w-full text-sm file:mr-3 file:h-10 file:rounded-lg file:border-0 file:bg-secondary file:px-4 file:text-sm file:font-medium" />
                                </Field>
                                <label className="flex min-h-11 cursor-pointer items-center gap-3 text-sm">
                                    <input type="checkbox" className="size-5 accent-[var(--primary)]" checked={data.is_featured} onChange={(e) => setData('is_featured', e.target.checked)} />
                                    Tampilkan sebagai buku pilihan di beranda
                                </label>
                                {!book && (
                                    <Field label="Eksemplar awal" htmlFor="initial_copies" error={errors.initial_copies} hint="Isi 0 jika eksemplar baru ditambahkan nanti.">
                                        <Input id="initial_copies" type="number" min={0} max={50} inputMode="numeric" value={data.initial_copies} onChange={(e) => setData('initial_copies', e.target.value)} className="h-11 w-28 md:h-10" />
                                    </Field>
                                )}
                            </div>
                        </div>
                    </Panel>

                    <div className="flex justify-end gap-2">
                        <Button asChild variant="outline" className={TAP}>
                            <Link href={route('admin.books.index')}>Batal</Link>
                        </Button>
                        <Button type="submit" disabled={processing} className={TAP}>
                            {processing ? 'Menyimpan…' : book ? 'Simpan perubahan' : 'Tambah buku'}
                        </Button>
                    </div>
                </form>

                {book && <CopiesPanel book={book} copies={copies} />}
            </div>
        </AdminLayout>
    );
}
