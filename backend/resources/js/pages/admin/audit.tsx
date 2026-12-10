import { SelectField, useListFilters } from '@/components/admin/common';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import AdminLayout from '@/layouts/admin-layout';
import { formatDateTime } from '@/lib/format';
import type { SimplePaginated } from '@/types';
import { ScrollText } from 'lucide-react';

interface Log {
    id: number;
    actor: string;
    action: string;
    label: string;
    subject: string | null;
    created_at: string;
}

export default function Audit({ logs, actions, filters }: { logs: SimplePaginated<Log>; actions: { value: string; label: string }[]; filters: { action: string } }) {
    const [f, setF] = useListFilters('/admin/log', { action: filters.action });

    return (
        <AdminLayout title="Log aktivitas" description="Jejak tindakan petugas, urut dari yang terbaru.">
            <div className="space-y-4">
                <div className="md:max-w-xs">
                    <SelectField aria-label="Filter jenis aktivitas" value={f.action} onChange={(e) => setF('action', e.target.value)}>
                        <option value="">Semua aktivitas</option>
                        {actions.map((a) => (
                            <option key={a.value} value={a.value}>
                                {a.label}
                            </option>
                        ))}
                    </SelectField>
                </div>

                {logs.data.length === 0 ? (
                    <EmptyState icon={ScrollText} title="Belum ada aktivitas" description="Tindakan seperti menyetujui peminjaman atau mengubah buku akan tercatat di sini." />
                ) : (
                    <ol className="relative space-y-0 rounded-xl border border-border bg-surface px-4 py-2">
                        {logs.data.map((l) => (
                            <li key={l.id} className="relative flex gap-3 border-b border-border py-3 pl-5 text-[13px] last:border-b-0">
                                <span className="absolute top-[18px] left-0 size-2 rounded-full bg-primary" aria-hidden />
                                <div className="min-w-0 flex-1">
                                    <p>
                                        <span className="font-medium">{l.actor}</span> {l.label}
                                        {l.subject && <span className="text-muted-foreground"> · {l.subject}</span>}
                                    </p>
                                    <time dateTime={l.created_at} className="mt-0.5 block text-xs text-muted-foreground tabular">
                                        {formatDateTime(l.created_at)}
                                    </time>
                                </div>
                            </li>
                        ))}
                    </ol>
                )}
                <Pagination links={logs.links} className="pt-2" />
            </div>
        </AdminLayout>
    );
}
