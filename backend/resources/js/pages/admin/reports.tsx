import { Panel, Stat } from '@/components/admin/common';
import { Button } from '@/components/ui/button';
import AdminLayout from '@/layouts/admin-layout';
import { formatNumber } from '@/lib/format';
import { Printer } from 'lucide-react';
import { Area, AreaChart, Bar, BarChart, CartesianGrid, Legend, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';

interface Props {
    overview: { books: number; copies: number; copies_available: number; members: number; pending: number; borrowed: number; overdue: number; returned: number };
    monthly: { month: string; label: string; requested: number; returned: number }[];
    popular: { title: string; slug: string; loans: number }[];
    categories: { name: string; copies: number }[];
    returns: { returned: number; on_time: number; late: number; on_time_rate: number | null };
    topMembers: { id: number; name: string; loans: number }[];
    newMembers: number;
    requestsLast30: number;
}

const tick = { fontSize: 12, fill: 'var(--muted-foreground)' };
const tip = { background: 'var(--elevated)', border: '1px solid var(--border)', borderRadius: 8, fontSize: 12 };

function RankList({ rows, unit }: { rows: { key: string | number; label: string; value: number }[]; unit: string }) {
    if (rows.length === 0) return <p className="py-6 text-center text-sm text-muted-foreground">Belum ada data.</p>;
    return (
        <table className="w-full text-[13px]">
            <tbody className="divide-y divide-border">
                {rows.map((r, i) => (
                    <tr key={r.key} className="h-10">
                        <td className="w-6 text-xs text-muted-foreground tabular">{i + 1}</td>
                        <td className="py-2 pr-3">{r.label}</td>
                        <td className="text-right tabular">
                            {formatNumber(r.value)} {unit}
                        </td>
                    </tr>
                ))}
            </tbody>
        </table>
    );
}

export default function Reports({ overview, monthly, popular, categories, returns, topMembers, newMembers, requestsLast30 }: Props) {
    const hasMonthly = monthly.some((m) => m.requested > 0 || m.returned > 0);
    const cats = categories.filter((c) => c.copies > 0);

    return (
        <AdminLayout
            title="Laporan"
            description="Ringkasan 12 bulan terakhir, dihitung dari data peminjaman."
            actions={
                <Button variant="outline" size="sm" className="h-11 md:h-9 print:hidden" onClick={() => window.print()}>
                    <Printer aria-hidden /> Cetak
                </Button>
            }
        >
            <div className="space-y-6 print:space-y-4">
                <div className="grid grid-cols-2 gap-3 md:grid-cols-4 print:grid-cols-4">
                    <Stat label="Judul buku" value={formatNumber(overview.books)} />
                    <Stat label="Eksemplar" value={formatNumber(overview.copies)} hint={`${formatNumber(overview.copies_available)} tersedia`} />
                    <Stat label="Anggota" value={formatNumber(overview.members)} hint={`${formatNumber(newMembers)} baru (30 hari)`} />
                    <Stat label="Permintaan (30 hari)" value={formatNumber(requestsLast30)} />
                    <Stat label="Sedang dipinjam" value={formatNumber(overview.borrowed)} />
                    <Stat label="Terlambat" value={formatNumber(overview.overdue)} tone={overview.overdue > 0 ? 'destructive' : undefined} />
                    <Stat label="Sudah kembali" value={formatNumber(overview.returned)} />
                    <Stat label="Tepat waktu (90 hari)" value={returns.on_time_rate === null ? '—' : `${returns.on_time_rate}%`} hint={returns.returned ? `${returns.on_time} tepat, ${returns.late} terlambat` : 'Belum ada pengembalian'} />
                </div>

                <Panel title="Tren peminjaman" description="Diminta vs dikembalikan per bulan" className="break-inside-avoid">
                    {hasMonthly ? (
                        <div className="h-72" role="img" aria-label="Grafik area peminjaman diminta dan dikembalikan per bulan">
                            <ResponsiveContainer width="100%" height="100%">
                                <AreaChart data={monthly} margin={{ top: 4, right: 8, left: -20, bottom: 0 }}>
                                    <CartesianGrid vertical={false} stroke="var(--border)" />
                                    <XAxis dataKey="label" tickLine={false} axisLine={false} tick={tick} />
                                    <YAxis allowDecimals={false} tickLine={false} axisLine={false} tick={tick} />
                                    <Tooltip contentStyle={tip} />
                                    <Legend iconType="circle" wrapperStyle={{ fontSize: 12 }} />
                                    <Area type="monotone" dataKey="requested" name="Diminta" stroke="var(--chart-1)" fill="var(--chart-1)" fillOpacity={0.15} strokeWidth={2} isAnimationActive={false} />
                                    <Area type="monotone" dataKey="returned" name="Dikembalikan" stroke="var(--chart-2)" fill="var(--chart-2)" fillOpacity={0.15} strokeWidth={2} isAnimationActive={false} />
                                </AreaChart>
                            </ResponsiveContainer>
                        </div>
                    ) : (
                        <p className="py-16 text-center text-sm text-muted-foreground">Belum ada peminjaman dalam 12 bulan terakhir.</p>
                    )}
                </Panel>

                <Panel title="Sebaran eksemplar per kategori" className="break-inside-avoid">
                    {cats.length > 0 ? (
                        <div style={{ height: Math.max(180, cats.length * 36) }} role="img" aria-label="Grafik batang jumlah eksemplar per kategori">
                            <ResponsiveContainer width="100%" height="100%">
                                <BarChart data={cats} layout="vertical" margin={{ top: 0, right: 16, left: 0, bottom: 0 }}>
                                    <CartesianGrid horizontal={false} stroke="var(--border)" />
                                    <XAxis type="number" allowDecimals={false} tickLine={false} axisLine={false} tick={tick} />
                                    <YAxis type="category" dataKey="name" width={96} tickLine={false} axisLine={false} tick={tick} />
                                    <Tooltip cursor={{ fill: 'var(--secondary)' }} contentStyle={tip} />
                                    <Bar dataKey="copies" name="Eksemplar" fill="var(--chart-3)" radius={[0, 4, 4, 0]} isAnimationActive={false} />
                                </BarChart>
                            </ResponsiveContainer>
                        </div>
                    ) : (
                        <p className="py-10 text-center text-sm text-muted-foreground">Belum ada eksemplar yang dikategorikan.</p>
                    )}
                </Panel>

                <div className="grid gap-6 md:grid-cols-2 print:grid-cols-2">
                    <Panel title="10 buku terpopuler" className="break-inside-avoid">
                        <RankList rows={popular.map((b) => ({ key: b.slug, label: b.title, value: b.loans }))} unit="x" />
                    </Panel>
                    <Panel title="10 anggota teraktif" className="break-inside-avoid">
                        <RankList rows={topMembers.map((m) => ({ key: m.id, label: m.name, value: m.loans }))} unit="pinjam" />
                    </Panel>
                </div>
            </div>
        </AdminLayout>
    );
}
