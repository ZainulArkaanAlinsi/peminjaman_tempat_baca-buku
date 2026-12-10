import { cn } from '@/lib/utils';
import type { PaginationLink } from '@/types';
import { Link } from '@inertiajs/react';
import { ChevronLeft, ChevronRight } from 'lucide-react';

/** Works with both resource collections (meta.links) and plain paginators (links). */
export function Pagination({ links, className }: { links: PaginationLink[]; className?: string }) {
    if (links.length <= 3) return null;
    return (
        <nav aria-label="Halaman" className={cn('flex flex-wrap items-center justify-center gap-1', className)}>
            {links.map((link, i) => {
                const isPrev = i === 0;
                const isNext = i === links.length - 1;
                const label = isPrev ? <ChevronLeft className="size-4" aria-label="Sebelumnya" /> : isNext ? <ChevronRight className="size-4" aria-label="Berikutnya" /> : link.label;
                const base = 'grid h-11 min-w-11 place-items-center rounded-full px-3 text-sm tabular transition-colors';
                if (!link.url) {
                    return <span key={i} className={cn(base, 'text-muted-foreground/50')}>{label}</span>;
                }
                return (
                    <Link key={i} href={link.url} preserveScroll={false} className={cn(base, link.active ? 'bg-foreground font-semibold text-background' : 'hover:bg-secondary')} aria-current={link.active ? 'page' : undefined}>
                        {label}
                    </Link>
                );
            })}
        </nav>
    );
}
