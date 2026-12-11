import { BookCover } from '@/components/library/book-cover';
import { RatingStars } from '@/components/library/rating-stars';
import { cn } from '@/lib/utils';
import type { Book } from '@/types';
import { Link } from '@inertiajs/react';
import { BookOpenText, Check, Clock } from 'lucide-react';

/** Status badge: icon plus label, never colour alone. */
export function Availability({ book, className }: { book: Book; className?: string }) {
    if (book.copies_available === null) return null;
    return book.copies_available > 0 ? (
        <span className={cn('inline-flex shrink-0 items-center gap-1 rounded-full bg-accent px-2 py-0.5 text-xs font-semibold text-accent-foreground tabular', className)}>
            <Check className="size-3" strokeWidth={3} aria-hidden />
            {book.copies_available} tersedia
        </span>
    ) : (
        <span className={cn('inline-flex shrink-0 items-center gap-1 rounded-full bg-secondary px-2 py-0.5 text-xs font-semibold text-warning', className)}>
            <Clock className="size-3" strokeWidth={2.5} aria-hidden />
            Dipinjam
        </span>
    );
}

/** Grid card: generous 2:3 cover first, quiet metadata, availability pinned to the bottom. */
export function BookCard({ book, className, priority }: { book: Book; className?: string; priority?: boolean }) {
    return (
        <Link href={route('books.show', book.slug)} prefetch className={cn('group press flex h-full flex-col rounded-xl focus-visible:outline-offset-4', className)}>
            <BookCover src={book.cover_url} title={book.title} author={book.author} priority={priority} className="w-full transition-transform duration-200 ease-[var(--ease-spring)] group-hover:-translate-y-1" />
            <div className="mt-3 flex flex-1 flex-col gap-1">
                <h3 className="line-clamp-2 text-[15px] leading-5 font-semibold text-foreground">{book.title}</h3>
                {book.author && <p className="line-clamp-1 text-[13px] leading-[18px] text-muted-foreground">{book.author}</p>}
                <div className="mt-auto flex flex-wrap items-center gap-x-2 gap-y-1 pt-1.5">
                    <Availability book={book} />
                    <RatingStars value={book.rating} compact />
                </div>
            </div>
        </Link>
    );
}

/** List row: cover 64 to 96 wide, title, author, status, excerpt from sm. Used under 360 px and in list view. */
export function BookRow({ book }: { book: Book }) {
    return (
        <Link href={route('books.show', book.slug)} prefetch className="press flex gap-3.5 rounded-2xl bg-surface p-3 shadow-card transition-colors hover:bg-elevated sm:gap-5 sm:p-4">
            <BookCover src={book.cover_url} title={book.title} author={book.author} className="w-16 shrink-0 min-[400px]:w-20 sm:w-24" />
            <div className="min-w-0 flex-1 py-0.5">
                <h3 className="line-clamp-2 text-base leading-[22px] font-semibold">{book.title}</h3>
                {book.author && <p className="mt-0.5 line-clamp-1 text-sm text-muted-foreground">{book.author}</p>}
                {book.excerpt && <p className="mt-2 hidden line-clamp-2 text-sm text-muted-foreground sm:block">{book.excerpt}</p>}
                <div className="mt-2.5 flex flex-wrap items-center gap-x-2.5 gap-y-1.5 text-xs text-muted-foreground">
                    <Availability book={book} />
                    <RatingStars value={book.rating} count={book.rating_count} />
                    {book.has_digital && (
                        <span className="inline-flex items-center gap-1 font-medium text-accent-foreground">
                            <BookOpenText className="size-3.5" aria-hidden />
                            Online
                        </span>
                    )}
                </div>
                {(book.category || book.published_year) && (
                    <p className="mt-1.5 line-clamp-1 text-xs text-muted-foreground">
                        {book.category}
                        {book.category && book.published_year ? ' · ' : ''}
                        {book.published_year && <span className="tabular">{book.published_year}</span>}
                    </p>
                )}
            </div>
        </Link>
    );
}
