import { Download, RefreshCw, WifiOff, X } from 'lucide-react';
import { useEffect, useState } from 'react';

interface BeforeInstallPromptEvent extends Event {
    prompt: () => Promise<void>;
    userChoice: Promise<{ outcome: 'accepted' | 'dismissed' }>;
}

const DISMISS_KEY = 'pwa-install-dismissed';

/** Registers the service worker, offers install, announces updates and offline state. */
export function PwaManager({ offerInstall = true }: { offerInstall?: boolean }) {
    const [installEvent, setInstallEvent] = useState<BeforeInstallPromptEvent | null>(null);
    const [waiting, setWaiting] = useState<ServiceWorker | null>(null);
    const [offline, setOffline] = useState(typeof navigator !== 'undefined' && !navigator.onLine);

    useEffect(() => {
        if (!('serviceWorker' in navigator) || import.meta.env.DEV) return;
        let reloading = false;
        navigator.serviceWorker.register('/sw.js').then((reg) => {
            if (reg.waiting && navigator.serviceWorker.controller) setWaiting(reg.waiting);
            reg.addEventListener('updatefound', () => {
                const sw = reg.installing;
                sw?.addEventListener('statechange', () => {
                    if (sw.state === 'installed' && navigator.serviceWorker.controller) setWaiting(sw);
                });
            });
            const check = () => reg.update().catch(() => {});
            const id = window.setInterval(check, 60 * 60 * 1000);
            return () => window.clearInterval(id);
        });
        navigator.serviceWorker.addEventListener('controllerchange', () => {
            if (reloading) return;
            reloading = true;
            window.location.reload();
        });
    }, []);

    useEffect(() => {
        const onPrompt = (e: Event) => {
            e.preventDefault();
            if (!offerInstall || localStorage.getItem(DISMISS_KEY)) return;
            setInstallEvent(e as BeforeInstallPromptEvent);
        };
        const on = () => setOffline(false);
        const off = () => setOffline(true);
        window.addEventListener('beforeinstallprompt', onPrompt);
        window.addEventListener('online', on);
        window.addEventListener('offline', off);
        return () => {
            window.removeEventListener('beforeinstallprompt', onPrompt);
            window.removeEventListener('online', on);
            window.removeEventListener('offline', off);
        };
    }, [offerInstall]);

    const install = async () => {
        if (!installEvent) return;
        await installEvent.prompt();
        await installEvent.userChoice;
        setInstallEvent(null);
    };

    return (
        <div className="pointer-events-none fixed inset-x-0 bottom-[calc(var(--nav-h)+var(--sticky-h,0px)+12px)] z-50 flex flex-col items-center gap-2 px-4 md:bottom-6">
            {offline && (
                <div role="status" className="pointer-events-auto flex items-center gap-2 rounded-full bg-foreground px-4 py-2.5 text-sm text-background shadow-lg">
                    <WifiOff className="size-4" aria-hidden /> Kamu offline. Peminjaman butuh internet.
                </div>
            )}
            {waiting && (
                <div role="status" className="pointer-events-auto flex items-center gap-3 rounded-2xl bg-popover px-4 py-3 text-sm shadow-[0_12px_40px_-12px_rgba(0,0,0,0.3)]">
                    <span>Versi baru tersedia.</span>
                    <button type="button" onClick={() => waiting.postMessage('SKIP_WAITING')} className="inline-flex h-9 items-center gap-1.5 rounded-full bg-primary px-3.5 font-semibold text-primary-foreground">
                        <RefreshCw className="size-4" aria-hidden /> Muat ulang
                    </button>
                </div>
            )}
            {installEvent && !waiting && (
                <div className="pointer-events-auto flex w-full max-w-md items-center gap-3 rounded-2xl bg-popover p-3 pl-4 shadow-[0_12px_40px_-12px_rgba(0,0,0,0.3)]">
                    <img src="/icons/icon-192.png" alt="" className="size-10 rounded-[10px]" />
                    <div className="min-w-0 flex-1">
                        <p className="text-sm font-semibold">Pasang Buku Siap Pinjam</p>
                        <p className="text-xs text-muted-foreground">Buka lebih cepat dari layar utama.</p>
                    </div>
                    <button type="button" onClick={install} className="inline-flex h-10 items-center gap-1.5 rounded-full bg-primary px-4 text-sm font-semibold text-primary-foreground">
                        <Download className="size-4" aria-hidden /> Pasang
                    </button>
                    <button
                        type="button"
                        aria-label="Tutup"
                        onClick={() => {
                            localStorage.setItem(DISMISS_KEY, '1');
                            setInstallEvent(null);
                        }}
                        className="grid size-10 place-items-center rounded-full text-muted-foreground hover:bg-secondary"
                    >
                        <X className="size-4" />
                    </button>
                </div>
            )}
        </div>
    );
}
