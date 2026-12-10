import { DataTable, SearchInput, useListFilters, type Column } from '@/components/admin/common';
import { LoanActions } from '@/components/admin/loan-actions';
import { EmptyState } from '@/components/library/empty-state';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { Pagination } from '@/components/library/pagination';
import { Button } from '@/components/ui/button';
import AdminLayout from '@/layouts/admin-layout';
import { daysUntil, formatDate } from '@/lib/format';
import { cn } from '@/lib/utils';
import type { Loan, Paginated } from '@/types';
import { Download, Inbox } from 'lucide-react';

interface Props {
    loans: Paginated<Loan>;
    filters: { status: string; q: string };
    counts: Record<string, number>;
    statuses: { value: string; label: string }[];
}

function DueCell({ loan }: { loan: Loan }) {
    if (!loan.due_at) return <span className="text-muted-foreground">—</span>;
    const open = ['borrowed', 'overdue', 'return_requested'].includes(loan.status);
    const d = daysUntil(loan.due_at);
    return (
        <span className="tabular">
            {formatDate(loan.due_at)}
            {open && d !== null && <span className={cn('block text-xs', d < 0 ? 'text-destructive' : 'text-muted-foreground')}>{d < 0 ? `terlambat ${Math.abs(d)} hari` : d === 0 ? 'hari ini' : `${d} hari lagi`}</span>}
        </span>
    );
}

export default function Loans({ loans, filters, counts, statuses }: Props) {
    const [f, setF] = useListFilters('/admin/peminjaman', { status: filters.status, q: filters.q });
    const total = Object.values(counts).reduce((a, b) => a + b, 0);
    const exportParams: Record<string, string> = {};
    if (f.status) exportParams.status = f.status;
    if (f.q) exportParams.q = f.q;

    const columns: Column<Loan>[] = [
        {
            key: 'member',
            header: 'Anggota',
            cell: (l) => (
                <div className="min-w-0">
                    <p className="font-medium">{l.member?.name}</p>
                    <p className="text-xs text-muted-foreground">{l.member?.email}</p>
                </div>
            ),
        },
        { key: 'book', header: 'Buku', cell: (l) => <span className="line-clamp-2 max-w-64">{l.book.title}</span> },
        { key: 'copy', header: 'Kode', cell: (l) => <span className="tabular">{l.copy_code ?? '—'}</span> },
        { key: 'status', header: 'Status', cell: (l) => <LoanStatusBadge status={l.status} label={l.status_label} /> },
        { key: 'req', header: 'Diminta', cell: (l) => <span className="tabular">{formatDate(l.requested_at)}</span> },
        { key: 'due', header: 'Jatuh tempo', cell: (l) => <DueCell loan={l} /> },
        { key: 'act', header: 'Aksi', cell: (l) => <LoanActions loan={l} /> },
    ];

    return (
        <AdminLayout
            title="Peminjaman"
            description="Setujui, serahkan, dan terima kembali buku."
            actions={
                <Button asChild variant="outline" size="sm" className="h-11 md:h-9">
                    <a href={route('admin.loans.export', exportParams)}>
                        <Download aria-hidden /> Ekspor CSV
                    </a>
                </Button>
            }
        >
            <div className="space-y-4">
                <div role="tablist" aria-label="Filter status" className="-mx-4 flex gap-2 overflow-x-auto px-4 pb-1 scrollbar-none sm:mx-0 sm:px-0">
                    {[{ value: '', label: 'Semua', count: total }, ...statuses.map((s) => ({ ...s, count: counts[s.value] ?? 0 }))].map((s) => (
                        <button
                            key={s.value}
                            role="tab"
                            aria-selected={f.status === s.value}
                            onClick={() => setF('status', s.value)}
                            className={cn('flex h-11 shrink-0 items-center gap-1.5 rounded-full border px-3.5 text-[13px] font-medium whitespace-nowrap transition-colors md:h-9', f.status === s.value ? 'border-foreground bg-foreground text-background' : 'border-border bg-surface text-muted-foreground hover:text-foreground')}
                        >
                            {s.label}
                            <span className="tabular opacity-70">{s.count}</span>
                        </button>
                    ))}
                </div>
                <SearchInput value={f.q} onChange={(v) => setF('q', v, true)} placeholder="Cari anggota, judul, atau kode…" label="Cari peminjaman" />

                <DataTable
                    rows={loans.data}
                    rowKey={(l) => l.id}
                    columns={columns}
                    empty={<EmptyState icon={Inbox} title="Tidak ada peminjaman" description="Coba ganti filter status atau kata kunci pencarian." />}
                    card={(l) => (
                        <div className="space-y-3">
                            <div className="flex items-start justify-between gap-3">
                                <div className="min-w-0">
                                    <p className="line-clamp-2 text-sm font-medium">{l.book.title}</p>
                                    <p className="mt-0.5 text-xs text-muted-foreground">
                                        {l.member?.name}
                                        {l.copy_code && <span className="tabular"> · {l.copy_code}</span>}
                                    </p>
                                </div>
                                <LoanStatusBadge status={l.status} label={l.status_label} />
                            </div>
                            <dl className="grid grid-cols-2 gap-2 text-xs">
                                <div>
                                    <dt className="text-muted-foreground">Diminta</dt>
                                    <dd className="tabular">{formatDate(l.requested_at)}</dd>
                                </div>
                                <div>
                                    <dt className="text-muted-foreground">Jatuh tempo</dt>
                                    <dd>
                                        <DueCell loan={l} />
                                    </dd>
                                </div>
                            </dl>
                            {l.rejection_reason && <p className="text-xs text-destructive">Ditolak: {l.rejection_reason}</p>}
                            <LoanActions loan={l} />
                        </div>
                    )}
                />
                <Pagination links={loans.meta.links} className="pt-2" />
            </div>
        </AdminLayout>
    );
}
