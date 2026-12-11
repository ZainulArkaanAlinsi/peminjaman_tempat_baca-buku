import { cn } from '@/lib/utils';
import { Link } from '@inertiajs/react';
import { Search, X } from 'lucide-react';
import type { FormEvent, ReactNode } from 'react';

/** Pill search field with leading icon, clear button and focus ring. Used by home and catalogue. */
export function SearchField({
    id,
    value,
    onChange,
    onSubmit,
    onClear,
    placeholder = 'Cari judul, penulis, atau ISBN',
    className,
    submitLabel,
}: {
    id: string;
    value: string;
    onChange: (v: string) => void;
    onSubmit: (e: FormEvent) => void;
    onClear?: () => void;
    placeholder?: string;
    className?: string;
    submitLabel?: string;
}) {
    return (
        <form role="search" onSubmit={onSubmit} className={cn('flex h-[52px] items-center gap-2 rounded-full bg-surface pr-1.5 pl-4 shadow-card ring-1 ring-border transition-shadow focus-within:ring-2 focus-within:ring-ring', className)}>
            <Search className="size-5 shrink-0 text-muted-foreground" aria-hidden />
            <label htmlFor={id} className="sr-only">Cari judul, penulis, atau ISBN</label>
            <input id={id} type="search" enterKeyHint="search" value={value} onChange={(e) => onChange(e.target.value)} placeholder={placeholder} className="h-full min-w-0 flex-1 appearance-none bg-transparent text-base outline-none placeholder:text-muted-foreground [&::-webkit-search-cancel-button]:hidden" />
            {value && onClear && (
                <button type="button" aria-label="Hapus pencarian" onClick={onClear} className="grid size-11 shrink-0 place-items-center rounded-full text-muted-foreground hover:bg-secondary">
                    <X className="size-4" aria-hidden />
                </button>
            )}
            {submitLabel && (
                <button type="submit" className="press h-11 shrink-0 rounded-full bg-primary px-5 text-sm font-semibold text-primary-foreground">
                    {submitLabel}
                </button>
            )}
        </form>
    );
}

/** Category / filter chip. Renders a link when `href` is given, otherwise a toggle button. */
export function Chip({ children, active, href, onClick, className }: { children: ReactNode; active?: boolean; href?: string; onClick?: () => void; className?: string }) {
    const cls = cn(
        'press inline-flex min-h-11 shrink-0 items-center gap-1.5 rounded-full px-4 text-sm font-semibold whitespace-nowrap transition-colors',
        active ? 'bg-primary text-primary-foreground' : 'bg-surface text-foreground shadow-card hover:bg-accent',
        className,
    );
    return href ? (
        <Link href={href} className={cls} aria-current={active ? 'true' : undefined}>
            {children}
        </Link>
    ) : (
        <button type="button" onClick={onClick} aria-pressed={!!active} className={cls}>
            {children}
        </button>
    );
}

/** Info card: tinted or white surface block with consistent padding. */
export function InfoCard({ children, tone = 'surface', className }: { children: ReactNode; tone?: 'surface' | 'tint'; className?: string }) {
    return <div className={cn('rounded-2xl p-4', tone === 'tint' ? 'bg-accent text-accent-foreground' : 'bg-surface shadow-card', className)}>{children}</div>;
}
