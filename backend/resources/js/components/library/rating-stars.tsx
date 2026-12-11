import { cn } from '@/lib/utils';
import { Star } from 'lucide-react';

export function RatingStars({ value, count, size = 'sm', className, compact }: { value: number | null; count?: number; size?: 'sm' | 'md'; className?: string; compact?: boolean }) {
    if (value === null) {
        if (compact) return null;
        return <span className={cn('text-xs text-muted-foreground', className)}>Belum ada ulasan</span>;
    }
    return (
        <span className={cn('inline-flex items-center gap-1 tabular', size === 'md' ? 'text-sm' : 'text-xs', className)} aria-label={`Rating ${value} dari 5`}>
            <Star className={cn('fill-star text-star', size === 'md' ? 'size-4' : 'size-3.5')} aria-hidden />
            <span className="font-semibold text-amber-text">{value.toFixed(1)}</span>
            {count !== undefined && <span className="text-muted-foreground">({count})</span>}
        </span>
    );
}

/** Accessible 1–5 picker built on radio inputs. */
export function RatingInput({ value, onChange }: { value: number; onChange: (v: number) => void }) {
    return (
        <div role="radiogroup" aria-label="Pilih rating" className="flex gap-1">
            {[1, 2, 3, 4, 5].map((n) => (
                <label key={n} className="grid size-11 cursor-pointer place-items-center rounded-full transition-colors hover:bg-accent">
                    <input type="radio" name="rating" value={n} checked={value === n} onChange={() => onChange(n)} className="sr-only" />
                    <Star className={cn('size-6 transition-transform active:scale-90', n <= value ? 'fill-star text-star' : 'text-muted-foreground/50')} aria-hidden />
                    <span className="sr-only">{n} bintang</span>
                </label>
            ))}
        </div>
    );
}
