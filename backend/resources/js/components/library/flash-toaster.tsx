import type { SharedData } from '@/types';
import { usePage } from '@inertiajs/react';
import { useEffect } from 'react';
import { Toaster, toast } from 'sonner';

/** Shows session flash messages as toasts. Mounted once per layout. */
export function FlashToaster() {
    const { flash } = usePage<SharedData>().props;

    useEffect(() => {
        if (flash.success) toast.success(flash.success);
        if (flash.error) toast.error(flash.error);
    }, [flash.success, flash.error]);

    return (
        <Toaster
            position="top-center"
            toastOptions={{
                classNames: {
                    toast: '!rounded-2xl !border-border !bg-popover !text-popover-foreground !shadow-[0_12px_40px_-12px_rgba(0,0,0,0.25)]',
                    description: '!text-muted-foreground',
                },
            }}
        />
    );
}
