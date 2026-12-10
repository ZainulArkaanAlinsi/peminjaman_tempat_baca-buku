import { BookCover } from '@/components/library/book-cover';
import { RatingStars } from '@/components/library/rating-stars';
import { cn } from '@/lib/utils';
import type { Book } from '@/types';
import { Link } from '@inertiajs/react';

function Availability({ book }: { book: Book }) {
    if (book.copies_available === null) return null;
    return book.copies_available > 0 ? (
        <span className="inline-flex shrink-0 items-center gap-1.5 rounded-full bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground tabular">
            <span className="size-1.5 rounded-full bg-success" aria-hidden />
            {book.copies_available} tersedia
        </span>
    ) : (
        <span className="inline-flex shrink-0 items-center gap-1.5 rounded-full bg-secondary px-2 py-0.5 text-xs font-medium text-muted-foreground">
            <span className="size-1.5 rounded-full bg-warning" aria-hidden />
            Dipinjam
        </span>
    );
}

/** Grid card: cover first, quiet metadata. */
export function BookCard({ book, className, priority }: { book: Book; className?: string; priority?: boolean }) {
    return (
        <Link href={route('books.show', book.slug)} prefetch className={cn('group block rounded-xl focus-visible:outline-offset-4', className)}>
            <BookCover src={book.cover_url} title={book.title} author={book.author} priority={priority} className="transition-transform duration-300 ease-[var(--ease-spring)] group-hover:-translate-y-1 group-active:scale-[0.98]" />
            <div className="mt-3.5 space-y-1">
                <h3 className="line-clamp-2 font-serif text-[15px] leading-snug font-semibold text-foreground">{book.title}</h3>
                {book.author && <p className="line-clamp-1 text-[13px] text-muted-foreground">{book.author}</p>}
                <div className="flex items-center justify-between gap-2 pt-1">
                    <RatingStars value={book.rating} compact />
                    <Availability book={book} />
                </div>
            </div>
        </Link>
    );
}

/** List row: denser, shows excerpt and publication data. */
export function BookRow({ book }: { book: Book }) {
    return (
        <Link href={route('books.show', book.slug)} prefetch className="group flex gap-4 rounded-2xl border border-border/70 bg-surface p-3 shadow-card transition-colors hover:bg-elevated sm:gap-5 sm:p-4">
            <BookCover src={book.cover_url} title={book.title} author={book.author} className="w-20 shrink-0 sm:w-24" />
            <div className="min-w-0 flex-1 py-1">
                <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                        <h3 className="line-clamp-2 font-serif text-lg leading-snug font-semibold">{book.title}</h3>
                        {book.author && <p className="mt-0.5 line-clamp-1 text-sm text-muted-foreground">{book.author}</p>}
                    </div>
                    <Availability book={book} />
                </div>
                {book.excerpt && <p className="mt-2 line-clamp-2 hidden text-sm text-muted-foreground sm:block">{book.excerpt}</p>}
                <div className="mt-2.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted-foreground">
                    <RatingStars value={book.rating} count={book.rating_count} />
                    {book.category && <span>{book.category}</span>}
                    {book.published_year && <span className="tabular">{book.published_year}</span>}
                    {book.has_digital && <span className="rounded-full bg-accent px-2 py-0.5 font-medium text-accent-foreground">Bisa dibaca online</span>}
                </div>
            </div>
        </Link>
    );
}
