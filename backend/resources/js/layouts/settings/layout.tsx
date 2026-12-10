import AccountLayout from '@/layouts/account-layout';
import { cn } from '@/lib/utils';
import { Link, usePage } from '@inertiajs/react';
import type { ReactNode } from 'react';

const TABS = [
    { title: 'Profil', url: '/settings/profile' },
    { title: 'Kata sandi', url: '/settings/password' },
    { title: 'Tampilan', url: '/settings/appearance' },
];

/** Settings live inside the account area: AccountLayout + a small sub-navigation. */
export default function SettingsLayout({ title, description, children }: { title: string; description?: string; children: ReactNode }) {
    const path = new URL(usePage().url, 'http://x').pathname;

    return (
        <AccountLayout title={title} description={description}>
            <nav aria-label="Pengaturan akun" className="mb-8 inline-flex rounded-full bg-secondary p-1">
                {TABS.map((t) => (
                    <Link
                        key={t.url}
                        href={t.url}
                        aria-current={path === t.url ? 'page' : undefined}
                        className={cn('flex h-11 items-center rounded-full px-4 text-sm font-medium transition-colors md:h-10', path === t.url ? 'bg-background text-foreground shadow-sm' : 'text-muted-foreground hover:text-foreground')}
                    >
                        {t.title}
                    </Link>
                ))}
            </nav>
            <div className="max-w-xl space-y-12">{children}</div>
        </AccountLayout>
    );
}
