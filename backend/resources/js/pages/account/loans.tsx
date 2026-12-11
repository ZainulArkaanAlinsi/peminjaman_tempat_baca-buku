import { LoanCard } from '@/components/account/loan-card';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import { cn } from '@/lib/utils';
import type { LibraryRules, Loan, LoanStatus, Paginated } from '@/types';
import { Link, router } from '@inertiajs/react';
import { BookMarked } from 'lucide-react';

type Scope = 'active' | 'history' | 'all';

const SCOPES: { value: Scope; label: string }[] = [
    { value: 'active', label: 'Aktif' },
    { value: 'history', label: 'Riwayat' },
    { value: 'all', label: 'Semua' },
];

const EMPTY: Record<Scope, string> = {
    active: 'Tidak ada peminjaman aktif.',
    history: 'Belum ada riwayat peminjaman.',
    all: 'Kamu belum pernah meminjam buku.',
};

const GROUPS: { title: string; statuses: LoanStatus[] }[] = [
    { title: 'Terlambat', statuses: ['overdue'] },
    { title: 'Siap diambil', statuses: ['approved'] },
    { title: 'Sedang dipinjam', statuses: ['borrowed'] },
    { title: 'Menunggu pengembalian', statuses: ['return_requested'] },
    { title: 'Menunggu persetujuan', statuses: ['pending'] },
    { title: 'Selesai', statuses: ['returned', 'rejected', 'cancelled'] },
];

export default function Loans({ loans, scope, rules }: { loans: Paginated<Loan>; scope: Scope; rules?: LibraryRules }) {
    return (
        <AccountLayout title="Peminjaman" description="Pantau status, jatuh tempo, dan riwayat pinjamanmu.">
            <Seo title="Peminjaman saya" noindex />
            <div role="tablist" aria-label="Filter peminjaman" className="mb-5 inline-flex rounded-full bg-secondary p-1">
                {SCOPES.map((s) => (
                    <button
                        key={s.value}
                        role="tab"
                        aria-selected={scope === s.value}
                        onClick={() => router.get(route('account.loans'), { scope: s.value }, { preserveScroll: true, preserveState: true, replace: true })}
                        className={cn('h-11 rounded-full px-5 text-sm font-semibold transition-colors', scope === s.value ? 'bg-surface text-foreground shadow-card' : 'text-muted-foreground hover:text-foreground')}
                    >
                        {s.label}
                    </button>
                ))}
            </div>

            {loans.data.length === 0 ? (
                <EmptyState
                    icon={BookMarked}
                    title={EMPTY[scope]}
                    description="Temukan buku yang ingin kamu baca di katalog."
                    action={
                        <Button asChild className="h-11 px-6">
                            <Link href="/katalog">Jelajahi katalog</Link>
                        </Button>
                    }
                />
            ) : (
                <div className="space-y-6">
                    {GROUPS.map((g) => {
                        const list = loans.data.filter((l) => g.statuses.includes(l.status));
                        if (list.length === 0) return null;
                        return (
                            <section key={g.title} aria-label={g.title}>
                                <h2 className="mb-2.5 flex items-center gap-2 text-sm font-semibold">
                                    {g.title}
                                    <span className="grid min-w-5 place-items-center rounded-full bg-accent px-1.5 text-xs leading-5 text-accent-foreground tabular">{list.length}</span>
                                </h2>
                                <div className="space-y-3">
                                    {list.map((loan) => (
                                        <LoanCard key={loan.id} loan={loan} rules={rules} detailed />
                                    ))}
                                </div>
                            </section>
                        );
                    })}
                </div>
            )}
            <Pagination links={loans.meta.links} className="mt-8" />
        </AccountLayout>
    );
}
