import { cn } from '@/lib/utils';
import { BookOpen } from 'lucide-react';
import { useState } from 'react';

interface Props {
    src: string | null | undefined;
    title: string;
    className?: string;
    priority?: boolean;
    sizes?: string;
}

/** 2:3 cover with a typographic fallback, lazy loaded, fixed aspect ratio to avoid layout shift. */
export function BookCover({ src, title, className, priority = false }: Props) {
    const [failed, setFailed] = useState(false);
    const show = src && !failed;

    return (
        <div className={cn('relative aspect-[2/3] overflow-hidden rounded-[10px] bg-secondary shadow-[0_1px_2px_rgba(28,27,25,0.08),0_8px_24px_-12px_rgba(28,27,25,0.35)] dark:shadow-none', className)}>
            {show ? (
                <img
                    src={src}
                    alt={`Sampul ${title}`}
                    loading={priority ? 'eager' : 'lazy'}
                    decoding="async"
                    fetchPriority={priority ? 'high' : 'auto'}
                    onError={() => setFailed(true)}
                    className="size-full object-cover"
                />
            ) : (
                <div className="flex size-full flex-col justify-between bg-gradient-to-br from-accent to-secondary p-3">
                    <BookOpen className="size-5 text-primary/70" aria-hidden />
                    <span className="line-clamp-4 font-serif text-sm leading-snug font-medium text-foreground/80">{title}</span>
                </div>
            )}
            <div className="pointer-events-none absolute inset-y-0 left-0 w-1.5 bg-gradient-to-r from-black/15 to-transparent" aria-hidden />
        </div>
    );
}
