import { cn } from '@/lib/utils';
import type { LoanStatus } from '@/types';
import { AlertTriangle, CheckCircle2, Circle, Clock, PackageCheck, RotateCcw, XCircle } from 'lucide-react';

const STYLES: Record<LoanStatus, { className: string; icon: typeof Circle }> = {
    pending: { className: 'bg-secondary text-secondary-foreground', icon: Clock },
    approved: { className: 'bg-accent text-accent-foreground', icon: PackageCheck },
    borrowed: { className: 'bg-primary/12 text-primary', icon: Circle },
    return_requested: { className: 'bg-secondary text-secondary-foreground', icon: RotateCcw },
    overdue: { className: 'bg-destructive/12 text-destructive', icon: AlertTriangle },
    returned: { className: 'bg-success/12 text-success', icon: CheckCircle2 },
    rejected: { className: 'bg-destructive/10 text-destructive', icon: XCircle },
    cancelled: { className: 'bg-muted text-muted-foreground', icon: XCircle },
};

export function LoanStatusBadge({ status, label, className }: { status: LoanStatus; label: string; className?: string }) {
    const { className: tone, icon: Icon } = STYLES[status];
    return (
        <span className={cn('inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-medium whitespace-nowrap', tone, className)}>
            <Icon className="size-3.5" aria-hidden />
            {label}
        </span>
    );
}
