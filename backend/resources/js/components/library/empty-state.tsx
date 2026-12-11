import { cn } from '@/lib/utils';
import type { LucideIcon } from 'lucide-react';
import type { ReactNode } from 'react';

export function EmptyState({ icon: Icon, title, description, action, className }: { icon: LucideIcon; title: string; description?: string; action?: ReactNode; className?: string }) {
    return (
        <div className={cn('flex flex-col items-center justify-center rounded-2xl bg-surface px-6 py-12 text-center shadow-card', className)}>
            <div className="mb-4 grid size-14 place-items-center rounded-full bg-accent text-accent-foreground">
                <Icon className="size-6" aria-hidden />
            </div>
            <h3 className="font-serif text-[21px] leading-[26px] font-semibold">{title}</h3>
            {description && <p className="mt-1.5 max-w-sm text-sm text-muted-foreground text-balance">{description}</p>}
            {action && <div className="mt-6">{action}</div>}
        </div>
    );
}
