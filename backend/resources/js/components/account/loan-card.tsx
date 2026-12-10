import { ConfirmDialog, TAP } from '@/components/admin/common';
import { BookCover } from '@/components/library/book-cover';
import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { Button } from '@/components/ui/button';
import { daysUntil, formatDate } from '@/lib/format';
import type { Loan, LibraryRules } from '@/types';
import { Link, router } from '@inertiajs/react';
import { cn } from '@/lib/utils';
import { Check, X } from 'lucide-react';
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

type StepState = 'done' | 'active' | 'wait' | 'stop';

/** Vertical status stepper: done = green check, active = tint dot, waiting = hairline circle. */
function Stepper({ loan }: { loan: Loan }) {
    const stopped = loan.status === 'rejected' || loan.status === 'cancelled';
    const defs: [string, string | null][] = [
        ['Diminta', loan.requested_at],
        ['Disetujui', loan.approved_at],
        ['Dipinjam', loan.borrowed_at],
        ['Dikembalikan', loan.returned_at],
    ];
    const rows = defs.filter(([, v], i) => !stopped || v || i === 0);
    if (stopped) rows.push([loan.status === 'rejected' ? 'Ditolak' : 'Dibatalkan', loan.cancelled_at]);
    const firstOpen = rows.findIndex(([, v]) => !v);
    return (
        <ol className="space-y-0">
            {rows.map(([label, value], i) => {
                const last = i === rows.length - 1;
                const state: StepState = stopped && last ? 'stop' : value ? 'done' : i === firstOpen && !stopped ? 'active' : 'wait';
                return (
                    <li key={label} className="relative flex gap-3 pb-4 last:pb-0">
                        {!last && <span aria-hidden className={cn('absolute top-6 left-[11px] bottom-0 w-px', state === 'done' ? 'bg-success/50' : 'bg-border')} />}
                        <span className="relative grid size-6 shrink-0 place-items-center" aria-hidden>
                            {state === 'done' && <Check className="size-6 rounded-full bg-success p-1 text-white" strokeWidth={3} />}
                            {state === 'stop' && <X className="size-6 rounded-full bg-destructive p-1 text-white" strokeWidth={3} />}
                            {state === 'active' && <span className="grid size-6 place-items-center rounded-full border-2 border-primary"><span className="size-2.5 rounded-full bg-primary" /></span>}
                            {state === 'wait' && <span className="size-6 rounded-full border border-border" />}
                        </span>
                        <div className="flex min-w-0 flex-1 items-baseline justify-between gap-3 pt-0.5">
                            <span className={cn('text-sm', state === 'wait' ? 'text-muted-foreground' : 'font-medium')}>{label}</span>
                            <span className="text-xs text-muted-foreground tabular">{value ? formatDate(value) : state === 'active' ? 'Berlangsung' : ''}</span>
                        </div>
                    </li>
                );
            })}
        </ol>
    );
}

export function LoanCard({ loan, rules, detailed }: { loan: Loan; rules?: LibraryRules; detailed?: boolean }) {
    const [kind, setKind] = useState<'cancel' | 'return' | null>(null);
    const [busy, setBusy] = useState(false);
    const due = dueText(loan);

    const send = (name: string) =>
        router.post(route(name, loan.id), {}, { preserveScroll: true, onStart: () => setBusy(true), onFinish: () => setBusy(false), onSuccess: () => setKind(null) });

    return (
        <article className="flex gap-4 rounded-[20px] border border-border/70 bg-surface shadow-card p-4">
            <Link href={route('books.show', loan.book.slug)} className="w-16 shrink-0 sm:w-20" aria-label={`Buka ${loan.book.title}`}>
                <BookCover src={loan.book.cover_url} title={loan.book.title} />
            </Link>
            <div className="min-w-0 flex-1 space-y-3">
                <div className="flex flex-wrap items-start justify-between gap-2">
                    <div className="min-w-0">
                        <h3 className="line-clamp-2 font-serif text-lg leading-snug font-semibold">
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
                    <div className="space-y-3 border-t-[0.5px] border-border pt-4">
                        <Stepper loan={loan} />
                        {loan.due_at && (
                            <div className="flex justify-between gap-3 text-sm">
                                <span className="text-muted-foreground">Jatuh tempo</span>
                                <span className="tabular">{formatDate(loan.due_at)}</span>
                            </div>
                        )}
                        {loan.copy_code && (
                            <div className="flex justify-between gap-3 text-sm">
                                <span className="text-muted-foreground">Kode eksemplar</span>
                                <span className="tabular">{loan.copy_code}</span>
                            </div>
                        )}
                    </div>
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
