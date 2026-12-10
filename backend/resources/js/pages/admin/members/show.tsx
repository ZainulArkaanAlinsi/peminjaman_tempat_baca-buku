import { ConfirmDialog, DataTable, Panel, SelectField, Stat, TAP, type Column } from '@/components/admin/common';
import { MemberStatus, roleLabel } from '@/components/admin/member';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { Pagination } from '@/components/library/pagination';
import { Button } from '@/components/ui/button';
import { Label } from '@/components/ui/label';
import AdminLayout from '@/layouts/admin-layout';
import { formatDate, formatNumber } from '@/lib/format';
import type { Loan, Paginated } from '@/types';
import { Link, useForm } from '@inertiajs/react';
import { useState } from 'react';

interface Member {
    id: number;
    name: string;
    email: string;
    phone: string | null;
    role: 'member' | 'admin';
    status: 'active' | 'suspended';
    email_verified: boolean;
    created_at: string;
}
interface Props {
    member: Member;
    loans: Paginated<Loan>;
    counts: { active: number; returned: number; overdue: number; reviews: number };
}

export default function MemberShow({ member, loans, counts }: Props) {
    const form = useForm({ status: member.status, role: member.role });
    const [confirm, setConfirm] = useState(false);
    const dirty = form.data.status !== member.status || form.data.role !== member.role;

    const save = () =>
        form.patch(route('admin.members.update', member.id), { preserveScroll: true, onSuccess: () => setConfirm(false), onError: () => setConfirm(false) });

    const columns: Column<Loan>[] = [
        { key: 'book', header: 'Buku', cell: (l) => <span className="line-clamp-2 max-w-72 font-medium">{l.book.title}</span> },
        { key: 'status', header: 'Status', cell: (l) => <LoanStatusBadge status={l.status} label={l.status_label} /> },
        { key: 'req', header: 'Diminta', cell: (l) => <span className="tabular">{formatDate(l.requested_at)}</span> },
        { key: 'due', header: 'Jatuh tempo', cell: (l) => <span className="tabular">{formatDate(l.due_at)}</span> },
        { key: 'ret', header: 'Dikembalikan', cell: (l) => <span className="tabular">{formatDate(l.returned_at)}</span> },
    ];

    return (
        <AdminLayout
            title={member.name}
            description={member.email}
            actions={
                <Button asChild variant="ghost" size="sm" className={TAP}>
                    <Link href={route('admin.members.index')}>Kembali ke anggota</Link>
                </Button>
            }
        >
            <div className="space-y-6">
                <div className="grid gap-6 lg:grid-cols-3">
                    <Panel title="Profil" className="lg:col-span-1">
                        <dl className="space-y-2.5 text-[13px]">
                            <div className="flex justify-between gap-3">
                                <dt className="text-muted-foreground">Status</dt>
                                <dd>
                                    <MemberStatus status={member.status} />
                                </dd>
                            </div>
                            <div className="flex justify-between gap-3">
                                <dt className="text-muted-foreground">Peran</dt>
                                <dd>{roleLabel(member.role)}</dd>
                            </div>
                            <div className="flex justify-between gap-3">
                                <dt className="text-muted-foreground">Telepon</dt>
                                <dd className="tabular">{member.phone ?? '—'}</dd>
                            </div>
                            <div className="flex justify-between gap-3">
                                <dt className="text-muted-foreground">Email</dt>
                                <dd>{member.email_verified ? 'Terverifikasi' : 'Belum terverifikasi'}</dd>
                            </div>
                            <div className="flex justify-between gap-3">
                                <dt className="text-muted-foreground">Bergabung</dt>
                                <dd className="tabular">{formatDate(member.created_at)}</dd>
                            </div>
                        </dl>
                    </Panel>

                    <div className="grid grid-cols-2 gap-3 lg:col-span-2">
                        <Stat label="Sedang dipinjam" value={formatNumber(counts.active)} />
                        <Stat label="Terlambat" value={formatNumber(counts.overdue)} tone={counts.overdue > 0 ? 'destructive' : undefined} />
                        <Stat label="Sudah dikembalikan" value={formatNumber(counts.returned)} />
                        <Stat label="Ulasan" value={formatNumber(counts.reviews)} />
                    </div>
                </div>

                <Panel title="Akun" description="Penangguhan memutus sesi anggota dan menahan peminjaman baru.">
                    <form
                        onSubmit={(e) => {
                            e.preventDefault();
                            if (dirty) setConfirm(true);
                        }}
                        className="flex flex-col gap-3 sm:flex-row sm:items-end"
                    >
                        <div className="grid gap-1.5 sm:w-48">
                            <Label htmlFor="m-status">Status</Label>
                            <SelectField id="m-status" value={form.data.status} onChange={(e) => form.setData('status', e.target.value as Member['status'])}>
                                <option value="active">Aktif</option>
                                <option value="suspended">Ditangguhkan</option>
                            </SelectField>
                            {form.errors.status && <p className="text-xs text-destructive">{form.errors.status}</p>}
                        </div>
                        <div className="grid gap-1.5 sm:w-48">
                            <Label htmlFor="m-role">Peran</Label>
                            <SelectField id="m-role" value={form.data.role} onChange={(e) => form.setData('role', e.target.value as Member['role'])}>
                                <option value="member">Anggota</option>
                                <option value="admin">Admin</option>
                            </SelectField>
                            {form.errors.role && <p className="text-xs text-destructive">{form.errors.role}</p>}
                        </div>
                        <Button type="submit" className={TAP} disabled={!dirty || form.processing}>
                            Simpan perubahan
                        </Button>
                    </form>
                </Panel>

                <div className="space-y-3">
                    <h2 className="text-sm font-semibold">Riwayat peminjaman</h2>
                    <DataTable
                        rows={loans.data}
                        rowKey={(l) => l.id}
                        columns={columns}
                        empty={<p className="rounded-xl border border-border bg-surface py-10 text-center text-sm text-muted-foreground">Anggota ini belum pernah meminjam.</p>}
                        card={(l) => (
                            <div className="space-y-2">
                                <div className="flex items-start justify-between gap-3">
                                    <p className="line-clamp-2 text-sm font-medium">{l.book.title}</p>
                                    <LoanStatusBadge status={l.status} label={l.status_label} />
                                </div>
                                <p className="text-xs text-muted-foreground tabular">
                                    Diminta {formatDate(l.requested_at)}
                                    {l.due_at && ` · tempo ${formatDate(l.due_at)}`}
                                </p>
                            </div>
                        )}
                    />
                    <Pagination links={loans.meta.links} className="pt-2" />
                </div>
            </div>

            <ConfirmDialog
                open={confirm}
                onOpenChange={setConfirm}
                title="Simpan perubahan akun?"
                description={form.data.status === 'suspended' ? `${member.name} akan ditangguhkan dan semua sesinya diakhiri.` : `Status dan peran ${member.name} akan diperbarui.`}
                confirmLabel="Simpan"
                destructive={form.data.status === 'suspended'}
                processing={form.processing}
                onConfirm={save}
            />
        </AdminLayout>
    );
}
