import { DataTable, SearchInput, SelectField, TAP, useListFilters, type Column } from '@/components/admin/common';
import { MemberStatus, roleLabel } from '@/components/admin/member';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Button } from '@/components/ui/button';
import AdminLayout from '@/layouts/admin-layout';
import { formatDate, formatNumber } from '@/lib/format';
import type { SimplePaginated } from '@/types';
import { Link } from '@inertiajs/react';
import { Users } from 'lucide-react';

interface Member {
    id: number;
    name: string;
    email: string;
    role: 'member' | 'admin';
    status: 'active' | 'suspended';
    created_at: string;
    active_loans: number;
    overdue_loans: number;
    total_loans: number;
}
interface Props {
    members: SimplePaginated<Member>;
    filters: { q: string; status: string; role: string };
}

export default function MembersIndex({ members, filters }: Props) {
    const [f, setF] = useListFilters('/admin/anggota', { q: filters.q, status: filters.status, role: filters.role });

    const columns: Column<Member>[] = [
        {
            key: 'name',
            header: 'Anggota',
            cell: (m) => (
                <div className="min-w-0">
                    <p className="font-medium">{m.name}</p>
                    <p className="text-xs text-muted-foreground">{m.email}</p>
                </div>
            ),
        },
        { key: 'role', header: 'Peran', cell: (m) => roleLabel(m.role) },
        { key: 'status', header: 'Status', cell: (m) => <MemberStatus status={m.status} /> },
        { key: 'active', header: 'Aktif', align: 'right', cell: (m) => formatNumber(m.active_loans) },
        { key: 'overdue', header: 'Terlambat', align: 'right', cell: (m) => <span className={m.overdue_loans > 0 ? 'font-medium text-destructive' : ''}>{formatNumber(m.overdue_loans)}</span> },
        { key: 'total', header: 'Total', align: 'right', cell: (m) => formatNumber(m.total_loans) },
        { key: 'since', header: 'Bergabung', cell: (m) => <span className="tabular">{formatDate(m.created_at)}</span> },
        {
            key: 'act',
            header: '',
            align: 'right',
            cell: (m) => (
                <Button asChild size="sm" variant="outline" className={TAP}>
                    <Link href={route('admin.members.show', m.id)}>Detail</Link>
                </Button>
            ),
        },
    ];

    return (
        <AdminLayout title="Anggota" description="Lihat aktivitas dan kelola akun anggota.">
            <div className="space-y-4">
                <div className="flex flex-col gap-2 md:flex-row md:items-center">
                    <SearchInput value={f.q} onChange={(v) => setF('q', v, true)} placeholder="Cari nama atau email…" label="Cari anggota" />
                    <SelectField aria-label="Filter status" value={f.status} onChange={(e) => setF('status', e.target.value)} className="md:w-40">
                        <option value="">Semua status</option>
                        <option value="active">Aktif</option>
                        <option value="suspended">Ditangguhkan</option>
                    </SelectField>
                    <SelectField aria-label="Filter peran" value={f.role} onChange={(e) => setF('role', e.target.value)} className="md:w-40">
                        <option value="">Semua peran</option>
                        <option value="member">Anggota</option>
                        <option value="admin">Admin</option>
                    </SelectField>
                </div>
                <DataTable
                    rows={members.data}
                    rowKey={(m) => m.id}
                    columns={columns}
                    empty={<EmptyState icon={Users} title="Tidak ada anggota" description="Coba ubah kata kunci atau filter." />}
                    card={(m) => (
                        <div className="space-y-3">
                            <div className="flex items-start justify-between gap-3">
                                <div className="min-w-0">
                                    <p className="text-sm font-medium">{m.name}</p>
                                    <p className="truncate text-xs text-muted-foreground">{m.email}</p>
                                </div>
                                <MemberStatus status={m.status} />
                            </div>
                            <p className="text-xs text-muted-foreground tabular">
                                {roleLabel(m.role)} · {m.active_loans} aktif · {m.overdue_loans} terlambat · {m.total_loans} total
                            </p>
                            <Button asChild size="sm" variant="outline" className={TAP}>
                                <Link href={route('admin.members.show', m.id)}>Detail</Link>
                            </Button>
                        </div>
                    )}
                />
                <Pagination links={members.links} className="pt-2" />
            </div>
        </AdminLayout>
    );
}
