import { ConfirmDialog, DataTable, DIALOG_CLASS, ErrorText, SearchInput, TAP, useListFilters, type Column } from '@/components/admin/common';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import AdminLayout from '@/layouts/admin-layout';
import { formatNumber } from '@/lib/format';
import type { SimplePaginated } from '@/types';
import { router, useForm } from '@inertiajs/react';
import { FolderTree, Pencil, Plus, Trash2 } from 'lucide-react';
import { useState, type FormEvent } from 'react';

interface Item {
    id: number;
    name: string;
    slug: string;
    description: string | null;
    books_count: number;
}
interface Props {
    type: 'kategori' | 'penulis' | 'penerbit';
    title: string;
    hasDescription: boolean;
    items: SimplePaginated<Item>;
    filters: { q: string };
}

export default function Taxonomy({ type, title, hasDescription, items, filters }: Props) {
    const [f, setF] = useListFilters(`/admin/data/${type}`, { q: filters.q });
    const [editing, setEditing] = useState<Item | 'new' | null>(null);
    const [del, setDel] = useState<Item | null>(null);
    const [busy, setBusy] = useState(false);
    const form = useForm({ name: '', description: '' });
    const lower = title.toLowerCase();

    const openForm = (item: Item | 'new') => {
        form.clearErrors();
        form.setData(item === 'new' ? { name: '', description: '' } : { name: item.name, description: item.description ?? '' });
        setEditing(item);
    };
    const submit = (e: FormEvent) => {
        e.preventDefault();
        const opts = { preserveScroll: true, onSuccess: () => setEditing(null) };
        if (editing === 'new') form.post(route('admin.taxonomy.store', type), opts);
        else if (editing) form.put(route('admin.taxonomy.update', [type, editing.id]), opts);
    };
    const remove = () => {
        if (!del) return;
        router.delete(route('admin.taxonomy.destroy', [type, del.id]), { preserveScroll: true, onStart: () => setBusy(true), onFinish: () => setBusy(false), onSuccess: () => setDel(null) });
    };

    const actions = (i: Item) => (
        <div className="flex items-center justify-end gap-1">
            <Button size="sm" variant="outline" className={TAP} onClick={() => openForm(i)}>
                <Pencil aria-hidden /> Ubah
            </Button>
            <Button size="icon" variant="ghost" className="size-11 text-destructive md:size-9" aria-label={`Hapus ${i.name}`} onClick={() => setDel(i)}>
                <Trash2 aria-hidden />
            </Button>
        </div>
    );

    const columns: Column<Item>[] = [
        { key: 'name', header: 'Nama', cell: (i) => <span className="font-medium">{i.name}</span> },
        ...(hasDescription ? [{ key: 'desc', header: 'Deskripsi', cell: (i: Item) => <span className="line-clamp-1 max-w-80 text-muted-foreground">{i.description ?? '—'}</span> }] : []),
        { key: 'count', header: 'Buku', align: 'right' as const, cell: (i: Item) => formatNumber(i.books_count) },
        { key: 'act', header: '', align: 'right' as const, cell: actions },
    ];

    return (
        <AdminLayout
            title={title}
            description={`Kelola daftar ${lower} yang dipakai di katalog.`}
            actions={
                <Button size="sm" className={TAP} onClick={() => openForm('new')}>
                    <Plus aria-hidden /> Tambah {lower}
                </Button>
            }
        >
            <div className="space-y-4">
                <SearchInput value={f.q} onChange={(v) => setF('q', v, true)} placeholder={`Cari ${lower}…`} label={`Cari ${lower}`} />
                <DataTable
                    rows={items.data}
                    rowKey={(i) => i.id}
                    columns={columns}
                    empty={<EmptyState icon={FolderTree} title={`Belum ada ${lower}`} description={f.q ? 'Tidak ada hasil untuk pencarian ini.' : `Tambahkan ${lower} pertama.`} />}
                    card={(i) => (
                        <div className="space-y-2">
                            <div className="flex items-start justify-between gap-3">
                                <p className="text-sm font-medium">{i.name}</p>
                                <span className="text-xs text-muted-foreground tabular">{formatNumber(i.books_count)} buku</span>
                            </div>
                            {hasDescription && i.description && <p className="line-clamp-2 text-xs text-muted-foreground">{i.description}</p>}
                            {actions(i)}
                        </div>
                    )}
                />
                <Pagination links={items.links} className="pt-2" />
            </div>

            <Dialog open={editing !== null} onOpenChange={(o) => !o && setEditing(null)}>
                <DialogContent className={DIALOG_CLASS}>
                    <form onSubmit={submit} className="grid gap-4">
                        <DialogHeader>
                            <DialogTitle>{editing === 'new' ? `Tambah ${lower}` : `Ubah ${lower}`}</DialogTitle>
                            <DialogDescription>Nama harus unik dan akan tampil di katalog publik.</DialogDescription>
                        </DialogHeader>
                        <div className="grid gap-1.5">
                            <Label htmlFor="tax-name">Nama</Label>
                            <Input id="tax-name" value={form.data.name} onChange={(e) => form.setData('name', e.target.value)} required maxLength={120} className="h-11 md:h-10" />
                            <ErrorText message={form.errors.name} />
                        </div>
                        {hasDescription && (
                            <div className="grid gap-1.5">
                                <Label htmlFor="tax-desc">Deskripsi (opsional)</Label>
                                <textarea id="tax-desc" rows={3} maxLength={500} value={form.data.description} onChange={(e) => form.setData('description', e.target.value)} className="w-full rounded-md border border-input bg-background px-3 py-2 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden" />
                                <ErrorText message={form.errors.description} />
                            </div>
                        )}
                        <DialogFooter className="gap-2 sm:gap-0">
                            <Button type="button" variant="outline" className={TAP} onClick={() => setEditing(null)}>
                                Batal
                            </Button>
                            <Button type="submit" className={TAP} disabled={form.processing}>
                                Simpan
                            </Button>
                        </DialogFooter>
                    </form>
                </DialogContent>
            </Dialog>
            <ConfirmDialog
                open={del !== null}
                onOpenChange={(o) => !o && setDel(null)}
                title={`Hapus ${lower} "${del?.name ?? ''}"?`}
                description={del && del.books_count > 0 ? `Masih dipakai ${del.books_count} buku, jadi penghapusan akan ditolak. Pindahkan bukunya dulu.` : 'Tindakan ini tidak bisa dibatalkan.'}
                confirmLabel="Hapus"
                destructive
                processing={busy}
                onConfirm={remove}
            />
        </AdminLayout>
    );
}
