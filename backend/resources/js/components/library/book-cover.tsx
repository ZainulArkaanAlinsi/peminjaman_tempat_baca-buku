import { cn } from '@/lib/utils';
import type { CSSProperties } from 'react';
import { useEffect, useState } from 'react';

interface Props {
    src: string | null | undefined;
    title: string;
    author?: string | null;
    className?: string;
    priority?: boolean;
    sizes?: string;
}

/** Book-cloth palettes: [base, deeper shade, foil/ink color]. */
const CLOTH: [string, string, string][] = [
    ['#193f2d', '#102a1e', '#e9dfb8'], // forest
    ['#7b2d33', '#561d23', '#f0d9b5'], // oxblood
    ['#223a5e', '#15263f', '#e8dcc0'], // navy
    ['#b9852b', '#8a5f1a', '#fbf1d6'], // ochre
    ['#5b3a63', '#3f2547', '#ecd9c2'], // plum
    ['#1f6b6b', '#134a4a', '#e6ecd2'], // teal
    ['#4b5563', '#323a45', '#eadfca'], // slate
    ['#b2573a', '#843c26', '#fbe9d0'], // terracotta
];

function hash(input: string) {
    let h = 2166136261;
    for (let i = 0; i < input.length; i++) {
        h ^= input.charCodeAt(i);
        h = Math.imul(h, 16777619);
    }
    return h >>> 0;
}

/** Deterministic, typographic cover for books without artwork. */
function GeneratedCover({ title, author }: { title: string; author?: string | null }) {
    const [base, deep, foil] = CLOTH[hash(title.toLowerCase()) % CLOTH.length];
    const style = {
        '--c1': base,
        '--c2': deep,
        '--foil': foil,
        backgroundColor: base,
        backgroundImage:
            'linear-gradient(135deg, rgb(255 255 255 / 0.14), transparent 45%, rgb(0 0 0 / 0.22)), repeating-linear-gradient(0deg, rgb(255 255 255 / 0.035) 0 1px, transparent 1px 3px), repeating-linear-gradient(90deg, rgb(0 0 0 / 0.04) 0 1px, transparent 1px 4px)',
        containerType: 'inline-size',
    } as CSSProperties;
    const small = title.length > 42;

    return (
        <div className="relative size-full text-center" style={style} role="img" aria-label={`Sampul ${title}`}>
            <div className="absolute inset-[7cqw] flex flex-col items-center justify-between border border-[color:var(--foil)]/45 px-[6cqw] py-[9cqw]" style={{ color: foil }}>
                <span className="block h-px w-[22cqw] bg-current opacity-60" aria-hidden />
                <span className={cn('line-clamp-5 font-cover leading-[1.12] font-medium text-balance', small ? 'text-[10cqw]' : 'text-[12.5cqw]')}>{title}</span>
                <div className="flex w-full flex-col items-center gap-[3cqw]">
                    <span className="block size-[3cqw] rotate-45 bg-current opacity-70" aria-hidden />
                    {author && <span className="line-clamp-2 text-[7.5cqw] leading-tight font-medium tracking-[0.12em] uppercase opacity-85">{author}</span>}
                </div>
            </div>
        </div>
    );
}

/** 2:3 cover. Real artwork when available, otherwise a generated cloth-bound cover. */
export function BookCover({ src, title, author, className, priority = false }: Props) {
    const [failed, setFailed] = useState(false);
    const [loaded, setLoaded] = useState(false);
    useEffect(() => {
        setFailed(false);
        setLoaded(false);
    }, [src]);
    const show = src && !failed;

    return (
        <div className={cn('shadow-cover relative isolate aspect-[2/3] overflow-hidden rounded-[6px] bg-secondary ring-1 ring-black/5 dark:ring-white/10', className)}>
            {/* generated cover is the placeholder while artwork loads, and the fallback when there is none */}
            <GeneratedCover title={title} author={author} />
            {show && (
                <img
                    src={src}
                    alt={`Sampul ${title}`}
                    loading={priority ? 'eager' : 'lazy'}
                    decoding="async"
                    fetchPriority={priority ? 'high' : 'auto'}
                    ref={(el) => {
                        if (el?.complete && el.naturalWidth > 0) setLoaded(true);
                    }}
                    onLoad={() => setLoaded(true)}
                    onError={() => setFailed(true)}
                    className={cn('absolute inset-0 size-full object-cover transition-opacity duration-200', loaded ? 'opacity-100' : 'opacity-0')}
                />
            )}
            {/* 3px spine strip on the left edge */}
            <div className="pointer-events-none absolute inset-y-0 left-0 w-[3px] bg-black/25" aria-hidden />
            <div className="pointer-events-none absolute inset-y-0 left-[3px] w-px bg-white/25" aria-hidden />
        </div>
    );
}
