import { Panel, Stat } from '@/components/admin/common';
import { LoanActions } from '@/components/admin/loan-actions';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import AdminLayout from '@/layouts/admin-layout';
import { formatDate, formatNumber, formatRelative } from '@/lib/format';
import type { Loan } from '@/types';
import { Link } from '@inertiajs/react';
import { Bar, BarChart, CartesianGrid, Legend, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';

interface Overview {
    books: number;
    copies: number;
    copies_available: number;
    members: number;
    pending: number;
    borrowed: number;
    overdue: number;
    returned: number;
}
interface Props {
    overview: Overview;
    monthly: { month: string; label: string; requested: number; returned: number }[];
    popular: { title: string; slug: string; loans: number }[];
    returns: { returned: number; on_time: number; late: number; on_time_rate: number | null };
    queue: { data: Loan[] };
    activity: { id: number; actor: string; label: string; subject: string | null; created_at: string }[];
}

export default function Dashboard({ overview, monthly, popular, returns, queue, activity }: Props) {
    const hasChart = monthly.some((m) => m.requested > 0 || m.returned > 0);

    return (
        <AdminLayout title="Ringkasan" description="Kondisi perpustakaan hari ini.">
            <div className="space-y-6">
                <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
                    <Stat label="Judul buku" value={formatNumber(overview.books)} />
                    <Stat label="Eksemplar" value={formatNumber(overview.copies)} hint={`${formatNumber(overview.copies_available)} tersedia`} />
                    <Stat label="Anggota" value={formatNumber(overview.members)} />
                    <Stat label="Menunggu persetujuan" value={formatNumber(overview.pending)} tone={overview.pending > 0 ? 'warning' : undefined} />
                    <Stat label="Sedang dipinjam" value={formatNumber(overview.borrowed)} />
                    <Stat label="Terlambat" value={formatNumber(overview.overdue)} tone={overview.overdue > 0 ? 'destructive' : undefined} />
                    <Stat label="Sudah kembali" value={formatNumber(overview.returned)} />
                    <Stat label="Tepat waktu (90 hari)" value={returns.on_time_rate === null ? '—' : `${returns.on_time_rate}%`} hint={returns.returned ? `${returns.on_time} dari ${returns.returned} pengembalian` : 'Belum ada pengembalian'} />
                </div>

                <Panel
                    title="Perlu tindakan"
                    description="Permintaan tertua lebih dulu."
                    flush
                    actions={
                        <Link href="/admin/peminjaman" className="text-xs text-primary hover:underline">
                            Semua peminjaman
                        </Link>
                    }
                >
                    {queue.data.length === 0 ? (
                        <p className="px-4 py-8 text-center text-sm text-muted-foreground">Tidak ada permintaan yang menunggu. Semua sudah ditangani.</p>
                    ) : (
                        <ul className="divide-y divide-border">
                            {queue.data.map((loan) => (
                                <li key={loan.id} className="flex flex-col gap-3 px-4 py-3 md:flex-row md:items-center md:justify-between">
                                    <div className="min-w-0">
                                        <p className="line-clamp-1 text-sm font-medium">{loan.book.title}</p>
                                        <p className="mt-0.5 text-xs text-muted-foreground">
                                            {loan.member?.name} · diminta {formatRelative(loan.requested_at)}
                                            {loan.due_at && loan.status === 'overdue' && <span className="text-destructive"> · jatuh tempo {formatDate(loan.due_at)}</span>}
                                        </p>
                                        <LoanStatusBadge status={loan.status} label={loan.status_label} className="mt-2" />
                                    </div>
                                    <LoanActions loan={loan} />
                                </li>
                            ))}
                        </ul>
                    )}
                </Panel>

                <div className="grid gap-6 lg:grid-cols-3">
                    <Panel title="Tren 6 bulan" description="Diminta vs dikembalikan" className="lg:col-span-2">
                        {hasChart ? (
                            <div className="h-64" role="img" aria-label="Grafik batang jumlah peminjaman diminta dan dikembalikan per bulan">
                                <ResponsiveContainer width="100%" height="100%">
                                    <BarChart data={monthly} margin={{ top: 4, right: 4, left: -20, bottom: 0 }}>
                                        <CartesianGrid vertical={false} stroke="var(--border)" />
                                        <XAxis dataKey="label" tickLine={false} axisLine={false} tick={{ fontSize: 12, fill: 'var(--muted-foreground)' }} />
                                        <YAxis allowDecimals={false} tickLine={false} axisLine={false} tick={{ fontSize: 12, fill: 'var(--muted-foreground)' }} />
                                        <Tooltip cursor={{ fill: 'var(--secondary)' }} contentStyle={{ background: 'var(--elevated)', border: '1px solid var(--border)', borderRadius: 8, fontSize: 12 }} />
                                        <Legend iconType="circle" wrapperStyle={{ fontSize: 12 }} />
                                        <Bar dataKey="requested" name="Diminta" fill="var(--chart-1)" radius={[4, 4, 0, 0]} />
                                        <Bar dataKey="returned" name="Dikembalikan" fill="var(--chart-2)" radius={[4, 4, 0, 0]} />
                                    </BarChart>
                                </ResponsiveContainer>
                            </div>
                        ) : (
                            <p className="py-16 text-center text-sm text-muted-foreground">Belum ada peminjaman dalam 6 bulan terakhir.</p>
                        )}
                    </Panel>

                    <Panel title="Buku terpopuler" description="Berdasarkan jumlah peminjaman">
                        {popular.length === 0 ? (
                            <p className="py-8 text-center text-sm text-muted-foreground">Belum ada data peminjaman.</p>
                        ) : (
                            <ol className="space-y-3">
                                {popular.map((b, i) => (
                                    <li key={b.slug} className="flex items-center gap-3 text-sm">
                                        <span className="w-4 text-xs text-muted-foreground tabular">{i + 1}</span>
                                        <Link href={route('books.show', b.slug)} className="min-w-0 flex-1 truncate hover:underline">
                                            {b.title}
                                        </Link>
                                        <span className="text-muted-foreground tabular">{b.loans}x</span>
                                    </li>
                                ))}
                            </ol>
                        )}
                    </Panel>
                </div>

                <Panel title="Aktivitas terbaru" actions={<Link href="/admin/log" className="text-xs text-primary hover:underline">Semua log</Link>} flush>
                    {activity.length === 0 ? (
                        <p className="px-4 py-8 text-center text-sm text-muted-foreground">Belum ada aktivitas tercatat.</p>
                    ) : (
                        <ul className="divide-y divide-border">
                            {activity.map((a) => (
                                <li key={a.id} className="flex items-start justify-between gap-4 px-4 py-2.5 text-[13px]">
                                    <p className="min-w-0">
                                        <span className="font-medium">{a.actor}</span> {a.label}
                                        {a.subject && <span className="text-muted-foreground"> · {a.subject}</span>}
                                    </p>
                                    <time dateTime={a.created_at} className="shrink-0 text-xs text-muted-foreground">
                                        {formatRelative(a.created_at)}
                                    </time>
                                </li>
                            ))}
                        </ul>
                    )}
                </Panel>
            </div>
        </AdminLayout>
    );
}
