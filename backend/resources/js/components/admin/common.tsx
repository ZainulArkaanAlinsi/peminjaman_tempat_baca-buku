import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { cn } from '@/lib/utils';
import { router } from '@inertiajs/react';
import { Search } from 'lucide-react';
import { useEffect, useRef, useState, type ReactNode, type SelectHTMLAttributes } from 'react';

/** Tap target >= 44px on mobile, compact on desktop. */
export const TAP = 'h-11 md:h-9';

export const DIALOG_CLASS = 'w-[calc(100%-2rem)] max-w-md rounded-2xl';

export function Panel({ title, description, actions, children, className, flush }: { title?: string; description?: string; actions?: ReactNode; children: ReactNode; className?: string; flush?: boolean }) {
    return (
        <section className={cn('rounded-xl border border-border bg-surface shadow-card', className)}>
            {(title || actions) && (
                <header className="hairline-b flex flex-wrap items-center justify-between gap-2 px-4 py-3">
                    <div>
                        {title && <h2 className="text-sm font-semibold">{title}</h2>}
                        {description && <p className="mt-0.5 text-xs text-muted-foreground">{description}</p>}
                    </div>
                    {actions}
                </header>
            )}
            <div className={flush ? '' : 'p-4'}>{children}</div>
        </section>
    );
}

export function Stat({ label, value, hint, tone }: { label: string; value: number | string; hint?: string; tone?: 'warning' | 'destructive' | 'success' }) {
    return (
        <div className="rounded-xl border border-border bg-surface shadow-card p-4">
            <p className="text-xs text-muted-foreground">{label}</p>
            <p className={cn('mt-1 text-2xl font-semibold tracking-tight tabular', tone === 'warning' && 'text-warning', tone === 'destructive' && 'text-destructive', tone === 'success' && 'text-success')}>{value}</p>
            {hint && <p className="mt-0.5 text-xs text-muted-foreground tabular">{hint}</p>}
        </div>
    );
}

export function SelectField({ className, children, ...props }: SelectHTMLAttributes<HTMLSelectElement>) {
    return (
        <select
            {...props}
            className={cn('h-11 w-full rounded-lg border border-input bg-background px-3 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden disabled:cursor-not-allowed disabled:opacity-50 md:h-9', className)}
        >
            {children}
        </select>
    );
}

export function SearchInput({ value, onChange, placeholder, label }: { value: string; onChange: (v: string) => void; placeholder: string; label: string }) {
    return (
        <div className="relative min-w-0 flex-1 md:max-w-xs">
            <Search className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden />
            <input
                type="search"
                aria-label={label}
                value={value}
                onChange={(e) => onChange(e.target.value)}
                placeholder={placeholder}
                className="h-11 w-full rounded-lg border border-input bg-background pr-3 pl-9 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden md:h-9"
            />
        </div>
    );
}

/** Keeps filter state in the query string via Inertia GET; text filters are debounced. */
export function useListFilters<T extends Record<string, string | boolean>>(url: string, initial: T) {
    const [values, setValues] = useState<T>(initial);
    const latest = useRef(values);
    const timer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);
    useEffect(() => () => clearTimeout(timer.current), []);

    const visit = (next: T) => {
        const params: Record<string, string> = {};
        Object.entries(next).forEach(([k, v]) => {
            if (v === true) params[k] = '1';
            else if (typeof v === 'string' && v !== '') params[k] = v;
        });
        router.get(url, params, { preserveState: true, preserveScroll: true, replace: true });
    };

    const set = <K extends keyof T>(key: K, value: T[K], debounce = false) => {
        const next = { ...latest.current, [key]: value };
        latest.current = next;
        setValues(next);
        clearTimeout(timer.current);
        if (debounce) timer.current = setTimeout(() => visit(next), 350);
        else visit(next);
    };

    return [values, set] as const;
}

export function ConfirmDialog({
    open,
    onOpenChange,
    title,
    description,
    confirmLabel,
    destructive,
    processing,
    onConfirm,
    children,
    disabled,
}: {
    open: boolean;
    onOpenChange: (open: boolean) => void;
    title: string;
    description?: string;
    confirmLabel: string;
    destructive?: boolean;
    processing?: boolean;
    onConfirm: () => void;
    children?: ReactNode;
    disabled?: boolean;
}) {
    return (
        <Dialog open={open} onOpenChange={onOpenChange}>
            <DialogContent className={DIALOG_CLASS}>
                <DialogHeader>
                    <DialogTitle>{title}</DialogTitle>
                    <DialogDescription>{description}</DialogDescription>
                </DialogHeader>
                {children}
                <DialogFooter className="gap-2 sm:gap-0">
                    <Button type="button" variant="outline" className={TAP} onClick={() => onOpenChange(false)}>
                        Batal
                    </Button>
                    <Button type="button" variant={destructive ? 'destructive' : 'default'} className={TAP} disabled={processing || disabled} onClick={onConfirm}>
                        {processing ? 'Memproses…' : confirmLabel}
                    </Button>
                </DialogFooter>
            </DialogContent>
        </Dialog>
    );
}

export interface Column<T> {
    key: string;
    header: string;
    cell: (row: T) => ReactNode;
    align?: 'right';
    className?: string;
}

/** Table from md up, stacked cards below. */
export function DataTable<T>({ rows, rowKey, columns, card, empty }: { rows: T[]; rowKey: (row: T) => string | number; columns: Column<T>[]; card: (row: T) => ReactNode; empty: ReactNode }) {
    if (rows.length === 0) return <>{empty}</>;
    return (
        <>
            <div className="hidden overflow-x-auto rounded-xl border border-border bg-surface shadow-card md:block">
                <table className="w-full text-[13px]">
                    <thead>
                        <tr className="hairline-b text-left text-xs text-muted-foreground">
                            {columns.map((c) => (
                                <th key={c.key} scope="col" className={cn('px-4 py-2.5 font-medium whitespace-nowrap', c.align === 'right' && 'text-right', c.className)}>
                                    {c.header}
                                </th>
                            ))}
                        </tr>
                    </thead>
                    <tbody className="divide-y divide-border">
                        {rows.map((row) => (
                            <tr key={rowKey(row)} className="align-middle hover:bg-elevated/60">
                                {columns.map((c) => (
                                    <td key={c.key} className={cn('min-h-10 px-4 py-2', c.align === 'right' && 'text-right tabular', c.className)}>
                                        {c.cell(row)}
                                    </td>
                                ))}
                            </tr>
                        ))}
                    </tbody>
                </table>
            </div>
            <ul className="space-y-3 md:hidden">
                {rows.map((row) => (
                    <li key={rowKey(row)} className="rounded-xl border border-border bg-surface shadow-card p-4">
                        {card(row)}
                    </li>
                ))}
            </ul>
        </>
    );
}

export function ErrorText({ message }: { message?: string }) {
    return message ? (
        <p role="alert" className="mt-1 text-xs text-destructive">
            {message}
        </p>
    ) : null;
}
