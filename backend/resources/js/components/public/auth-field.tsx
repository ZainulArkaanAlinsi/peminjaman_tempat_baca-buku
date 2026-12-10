import InputError from '@/components/input-error';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { cn } from '@/lib/utils';
import type { ComponentProps, ReactNode } from 'react';

type Props = Omit<ComponentProps<typeof Input>, 'id'> & { id: string; label: string; error?: string; aside?: ReactNode };

/** Labelled 48px input with inline error, used by all auth pages. */
export function AuthField({ id, label, error, aside, className, ...props }: Props) {
    return (
        <div className="grid gap-2">
            <div className="flex items-center justify-between gap-3">
                <Label htmlFor={id} className="text-sm font-medium">
                    {label}
                </Label>
                {aside}
            </div>
            <Input id={id} name={id} aria-invalid={error ? true : undefined} aria-describedby={error ? `${id}-error` : undefined} className={cn('h-12 rounded-xl bg-surface px-4 text-base', error && 'border-destructive', className)} {...props} />
            <InputError id={`${id}-error`} message={error} role="alert" />
        </div>
    );
}

export const authButton = 'h-12 w-full rounded-full text-base font-semibold';
