import { ConfirmDialog, TAP } from '@/components/admin/common';
import { BookCover } from '@/components/library/book-cover';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { Button } from '@/components/ui/button';
import { daysUntil, formatDate } from '@/lib/format';
import type { Loan, LibraryRules } from '@/types';
import { Link, router } from '@inertiajs/react';
import { useState } from 'react';

function dueText(loan: Loan): { text: string; late: boolean } | null {
    if (!loan.due_at || !['borrowed', 'overdue', 'return_requested'].includes(loan.status)) return null;
    const d = daysUntil(loan.due_at);
    if (d === null) return null;
    if (d < 0) return { text: `Terlambat ${Math.abs(d)} hari`, late: true };
    if (d === 0) return { text: 'Jatuh tempo hari ini', late: false };
    return { text: `${d} hari lagi`, late: false };
}

function pickupText(loan: Loan, rules?: LibraryRules): string {
    if (!rules) return 'Ambil di meja layanan secepatnya';
    const base = loan.approved_at ? new Date(loan.approved_at).getTime() : Date.now();
    const deadline = new Date(base + rules.pickup_days * 86_400_000).toISOString();
    const left = Math.max(daysUntil(deadline) ?? rules.pickup_days, 0);
    return left === 0 ? 'Ambil di meja layanan hari ini' : `Ambil di meja layanan dalam ${left} hari`;
}

function Step({ label, value }: { label: string; value: string | null }) {
    if (!value) return null;
    return (
        <div className="flex justify-between gap-3 text-sm">
            <dt className="text-muted-foreground">{label}</dt>
            <dd className="tabular">{formatDate(value)}</dd>
        </div>
    );
}

export function LoanCard({ loan, rules, detailed }: { loan: Loan; rules?: LibraryRules; detailed?: boolean }) {
    const [kind, setKind] = useState<'cancel' | 'return' | null>(null);
    const [busy, setBusy] = useState(false);
    const due = dueText(loan);

    const send = (name: string) =>
        router.post(route(name, loan.id), {}, { preserveScroll: true, onStart: () => setBusy(true), onFinish: () => setBusy(false), onSuccess: () => setKind(null) });

    return (
        <article className="flex gap-4 rounded-2xl bg-surface p-4">
            <Link href={route('books.show', loan.book.slug)} className="w-16 shrink-0 sm:w-20" aria-label={`Buka ${loan.book.title}`}>
                <BookCover src={loan.book.cover_url} title={loan.book.title} />
            </Link>
            <div className="min-w-0 flex-1 space-y-3">
                <div className="flex flex-wrap items-start justify-between gap-2">
                    <div className="min-w-0">
                        <h3 className="line-clamp-2 font-serif text-lg leading-snug font-medium">
                            <Link href={route('books.show', loan.book.slug)} className="hover:underline">
                                {loan.book.title}
                            </Link>
                        </h3>
                        {loan.book.author && <p className="line-clamp-1 text-sm text-muted-foreground">{loan.book.author}</p>}
                    </div>
                    <LoanStatusBadge status={loan.status} label={loan.status_label} />
                </div>

                {due && (
                    <p className={due.late ? 'text-sm font-medium text-destructive' : 'text-sm'}>
                        <span className="text-muted-foreground">Jatuh tempo </span>
                        <span className="tabular">{formatDate(loan.due_at)}</span> · <span className="tabular font-medium">{due.text}</span>
                    </p>
                )}
                {loan.status === 'approved' && <p className="text-sm font-medium text-primary">{pickupText(loan, rules)}</p>}
                {loan.status === 'pending' && <p className="text-sm text-muted-foreground">Menunggu persetujuan petugas.</p>}
                {loan.status === 'return_requested' && <p className="text-sm text-muted-foreground">Serahkan buku ke meja layanan untuk dikonfirmasi petugas.</p>}
                {loan.status === 'rejected' && loan.rejection_reason && (
                    <p className="rounded-lg bg-destructive/10 px-3 py-2 text-sm text-destructive">
                        <span className="font-medium">Alasan penolakan:</span> {loan.rejection_reason}
                    </p>
                )}

                {detailed && (
                    <dl className="space-y-1 border-t border-border pt-3">
                        <Step label="Diminta" value={loan.requested_at} />
                        <Step label="Disetujui" value={loan.approved_at} />
                        <Step label="Dipinjam" value={loan.borrowed_at} />
                        <Step label="Jatuh tempo" value={loan.due_at} />
                        <Step label="Dikembalikan" value={loan.returned_at} />
                        <Step label="Dibatalkan" value={loan.cancelled_at} />
                        {loan.copy_code && (
                            <div className="flex justify-between gap-3 text-sm">
                                <dt className="text-muted-foreground">Kode eksemplar</dt>
                                <dd className="tabular">{loan.copy_code}</dd>
                            </div>
                        )}
                    </dl>
                )}

                {(loan.can_cancel || loan.can_request_return) && (
                    <div className="flex flex-wrap gap-2">
                        {loan.can_request_return && (
                            <Button className={`${TAP} md:h-10`} onClick={() => setKind('return')}>
                                Kembalikan
                            </Button>
                        )}
                        {loan.can_cancel && (
                            <Button variant="outline" className={`${TAP} md:h-10`} onClick={() => setKind('cancel')}>
                                Batalkan
                            </Button>
                        )}
                    </div>
                )}
            </div>

            <ConfirmDialog
                open={kind === 'return'}
                onOpenChange={(o) => !o && setKind(null)}
                title="Kembalikan buku ini?"
                description="Pengembalian dicatat dulu. Serahkan bukunya ke meja layanan agar petugas bisa mengonfirmasi."
                confirmLabel="Kembalikan"
                processing={busy}
                onConfirm={() => send('account.loans.return')}
            />
            <ConfirmDialog
                open={kind === 'cancel'}
                onOpenChange={(o) => !o && setKind(null)}
                title="Batalkan peminjaman?"
                description="Permintaan ini dibatalkan dan eksemplar kembali tersedia untuk anggota lain."
                confirmLabel="Batalkan peminjaman"
                destructive
                processing={busy}
                onConfirm={() => send('account.loans.cancel')}
            />
        </article>
    );
}
