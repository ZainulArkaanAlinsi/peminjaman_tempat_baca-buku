import { BookCard } from '@/components/library/book-card';
import { cn } from '@/lib/utils';
import type { Book } from '@/types';
import { Link } from '@inertiajs/react';
import { ArrowRight } from 'lucide-react';
import type { ReactNode } from 'react';

export function Section({ title, description, href, hrefLabel = 'Lihat semua', children, className }: { title: string; description?: string; href?: string; hrefLabel?: string; children: ReactNode; className?: string }) {
    return (
        <section className={cn('mx-auto max-w-6xl px-5 py-10 sm:px-8 sm:py-14', className)}>
            <div className="mb-6 flex items-end justify-between gap-4">
                <div className="min-w-0">
                    <h2 className="font-serif text-2xl leading-tight font-semibold tracking-tight text-balance sm:text-3xl">{title}</h2>
                    {description && <p className="mt-1.5 text-sm text-muted-foreground">{description}</p>}
                </div>
                {href && (
                    <Link href={href} className="inline-flex h-11 shrink-0 items-center gap-1 rounded-full px-3 text-sm font-medium text-primary hover:bg-accent">
                        {hrefLabel}
                        <ArrowRight className="size-4" aria-hidden />
                    </Link>
                )}
            </div>
            {children}
        </section>
    );
}

/** Horizontal scroll rail on mobile, grid from md up. */
export function BookRail({ books, priority }: { books: Book[]; priority?: boolean }) {
    return (
        <ul className="scrollbar-none -mx-5 flex snap-x snap-mandatory gap-4 overflow-x-auto px-5 pb-2 sm:-mx-8 sm:px-8 md:mx-0 md:grid md:grid-cols-4 md:gap-x-6 md:gap-y-9 md:overflow-visible md:px-0 lg:grid-cols-5">
            {books.map((b, i) => (
                <li key={b.id} className="w-36 shrink-0 snap-start md:w-auto">
                    <BookCard book={b} priority={priority && i < 3} />
                </li>
            ))}
        </ul>
    );
}

export function BookGrid({ books }: { books: Book[] }) {
    return (
        <ul className="grid grid-cols-2 gap-x-4 gap-y-8 sm:grid-cols-3 sm:gap-x-6 md:grid-cols-4 lg:grid-cols-5">
            {books.map((b) => (
                <li key={b.id}>
                    <BookCard book={b} />
                </li>
            ))}
        </ul>
    );
}
