import { cn } from '@/lib/utils';

/** Open-book mark + wordmark. The mark alone is used for icons. */
export function LogoMark({ className }: { className?: string }) {
    return (
        <svg viewBox="0 0 32 32" aria-hidden="true" className={cn('size-8', className)}>
            <rect width="32" height="32" rx="9" className="fill-primary" />
            <path d="M16 10.2c-2.2-1.6-5.2-2.1-8-1.6v13.2c2.8-.5 5.8 0 8 1.6 2.2-1.6 5.2-2.1 8-1.6V8.6c-2.8-.5-5.8 0-8 1.6Z" className="fill-primary-foreground/95" />
            <path d="M16 10.2v13.2" className="stroke-primary" strokeWidth="1.4" />
        </svg>
    );
}

export function Logo({ className }: { className?: string }) {
    return (
        <span className={cn('inline-flex items-center gap-2.5', className)}>
            <LogoMark />
            <span className="font-serif text-[19px] leading-none font-semibold tracking-tight">Buku Siap Pinjam</span>
        </span>
    );
}
