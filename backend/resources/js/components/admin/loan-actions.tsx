import { ConfirmDialog, SelectField, TAP } from '@/components/admin/common';
import { Button } from '@/components/ui/button';
import { Label } from '@/components/ui/label';
import type { Loan } from '@/types';
import { router } from '@inertiajs/react';
import { useState } from 'react';

type Kind = 'approve' | 'reject' | 'handOver' | 'confirmReturn' | 'cancel' | null;

/** Status-aware action buttons + confirm dialogs for one loan (admin). */
export function LoanActions({ loan }: { loan: Loan }) {
    const [kind, setKind] = useState<Kind>(null);
    const [reason, setReason] = useState('');
    const [condition, setCondition] = useState('available');
    const [busy, setBusy] = useState(false);

    const close = () => {
        setKind(null);
        setReason('');
        setCondition('available');
    };
    const send = (name: string, data: Record<string, string> = {}) => {
        router.post(route(name, loan.id), data, {
            preserveScroll: true,
            onStart: () => setBusy(true),
            onFinish: () => setBusy(false),
            onSuccess: close,
        });
    };

    const s = loan.status;
    const title = loan.book.title;

    return (
        <>
            <div className="flex flex-wrap items-center gap-2">
                {s === 'pending' && (
                    <>
                        <Button size="sm" className={TAP} onClick={() => setKind('approve')}>
                            Setujui
                        </Button>
                        <Button size="sm" variant="outline" className={TAP} onClick={() => setKind('reject')}>
                            Tolak
                        </Button>
                    </>
                )}
                {s === 'approved' && (
                    <>
                        <Button size="sm" className={TAP} onClick={() => setKind('handOver')}>
                            Serahkan buku
                        </Button>
                        <Button size="sm" variant="outline" className={TAP} onClick={() => setKind('cancel')}>
                            Batalkan
                        </Button>
                    </>
                )}
                {(s === 'borrowed' || s === 'overdue' || s === 'return_requested') && (
                    <Button size="sm" className={TAP} onClick={() => setKind('confirmReturn')}>
                        Terima kembali
                    </Button>
                )}
            </div>

            <ConfirmDialog
                open={kind === 'approve'}
                onOpenChange={(o) => !o && close()}
                title="Setujui peminjaman?"
                description={`Satu eksemplar "${title}" akan disiapkan untuk ${loan.member?.name ?? 'anggota'}.`}
                confirmLabel="Setujui"
                processing={busy}
                onConfirm={() => send('admin.loans.approve')}
            />
            <ConfirmDialog
                open={kind === 'reject'}
                onOpenChange={(o) => !o && close()}
                title="Tolak permintaan?"
                description="Alasan akan dikirim ke anggota. Tulis yang jelas agar dia tahu langkah berikutnya."
                confirmLabel="Tolak"
                destructive
                processing={busy}
                disabled={reason.trim() === ''}
                onConfirm={() => send('admin.loans.reject', { reason: reason.trim() })}
            >
                <div className="grid gap-1.5">
                    <Label htmlFor={`reason-${loan.id}`}>Alasan penolakan</Label>
                    <textarea
                        id={`reason-${loan.id}`}
                        value={reason}
                        onChange={(e) => setReason(e.target.value)}
                        maxLength={500}
                        rows={3}
                        required
                        className="w-full rounded-lg border border-input bg-background px-3 py-2 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden"
                        placeholder="Contoh: stok sedang dipesan untuk acara kelas."
                    />
                </div>
            </ConfirmDialog>
            <ConfirmDialog
                open={kind === 'handOver'}
                onOpenChange={(o) => !o && close()}
                title="Serahkan buku?"
                description={`Masa pinjam "${title}" dimulai hari ini.`}
                confirmLabel="Serahkan buku"
                processing={busy}
                onConfirm={() => send('admin.loans.handOver')}
            />
            <ConfirmDialog
                open={kind === 'cancel'}
                onOpenChange={(o) => !o && close()}
                title="Batalkan peminjaman?"
                description="Eksemplar dikembalikan ke stok dan anggota diberi tahu."
                confirmLabel="Batalkan peminjaman"
                destructive
                processing={busy}
                onConfirm={() => send('admin.loans.cancel')}
            />
            <ConfirmDialog
                open={kind === 'confirmReturn'}
                onOpenChange={(o) => !o && close()}
                title="Terima pengembalian?"
                description="Periksa kondisi buku, lalu pilih status eksemplar setelah dikembalikan."
                confirmLabel="Terima kembali"
                processing={busy}
                onConfirm={() => send('admin.loans.confirmReturn', { condition })}
            >
                <div className="grid gap-1.5">
                    <Label htmlFor={`cond-${loan.id}`}>Kondisi eksemplar</Label>
                    <SelectField id={`cond-${loan.id}`} value={condition} onChange={(e) => setCondition(e.target.value)}>
                        <option value="available">Baik, siap dipinjam lagi</option>
                        <option value="maintenance">Perlu perbaikan</option>
                        <option value="lost">Hilang</option>
                    </SelectField>
                </div>
            </ConfirmDialog>
        </>
    );
}
