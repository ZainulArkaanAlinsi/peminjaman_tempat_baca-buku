import { BookCard, BookRow } from '@/components/library/book-card';
import { cn } from '@/lib/utils';
import type { Book } from '@/types';
import { Link } from '@inertiajs/react';
import { ChevronRight } from 'lucide-react';
import type { ReactNode } from 'react';

/** Section header: Fraunces title, optional description and "Lihat semua" link. */
export function SectionHeader({ title, description, href, hrefLabel = 'Lihat semua', className }: { title: string; description?: string; href?: string; hrefLabel?: string; className?: string }) {
    return (
        <div className={cn('mb-4 flex items-end justify-between gap-3 sm:mb-6', className)}>
            <div className="min-w-0">
                <h2 className="font-serif text-[21px] leading-[26px] font-semibold text-balance sm:text-3xl sm:leading-9">{title}</h2>
                {description && <p className="mt-1 text-sm text-muted-foreground">{description}</p>}
            </div>
            {href && (
                <Link href={href} className="-mr-2 inline-flex h-11 shrink-0 items-center gap-0.5 rounded-full px-3 text-sm font-semibold text-primary hover:bg-accent">
                    {hrefLabel}
                    <ChevronRight className="size-4" aria-hidden />
                </Link>
            )}
        </div>
    );
}

export function Section({ title, description, href, hrefLabel, children, className }: { title: string; description?: string; href?: string; hrefLabel?: string; children: ReactNode; className?: string }) {
    return (
        <section className={cn('mx-auto max-w-6xl px-5 py-4 sm:px-8 sm:py-8', className)}>
            <SectionHeader title={title} description={description} href={href} hrefLabel={hrefLabel} />
            {children}
        </section>
    );
}

/** Shelf: horizontal scroll rail on phones (cover 120 wide), grid from md up. */
export function BookRail({ books, priority }: { books: Book[]; priority?: boolean }) {
    return (
        <ul className="scrollbar-none -mx-5 flex snap-x snap-proximity gap-4 overflow-x-auto scroll-px-5 px-5 pb-3 sm:-mx-8 sm:scroll-px-8 sm:px-8 md:mx-0 md:grid md:grid-cols-4 md:gap-x-6 md:gap-y-9 md:overflow-visible md:px-0 lg:grid-cols-5">
            {books.map((b, i) => (
                <li key={b.id} className="w-[124px] shrink-0 snap-start min-[400px]:w-[132px] md:w-auto">
                    <BookCard book={b} priority={priority && i < 3} />
                </li>
            ))}
        </ul>
    );
}

/** Responsive catalogue grid: list rows under 360 px, 2 columns on phones, more on wider screens. */
export function BookGrid({ books, className }: { books: Book[]; className?: string }) {
    return (
        <>
            <ul className="space-y-3 min-[360px]:hidden">
                {books.map((b) => (
                    <li key={b.id}>
                        <BookRow book={b} />
                    </li>
                ))}
            </ul>
            <ul className={cn('hidden grid-cols-2 gap-x-4 gap-y-7 min-[360px]:grid sm:grid-cols-3 sm:gap-x-6 md:grid-cols-4 lg:grid-cols-5', className)}>
                {books.map((b) => (
                    <li key={b.id}>
                        <BookCard book={b} />
                    </li>
                ))}
            </ul>
        </>
    );
}
