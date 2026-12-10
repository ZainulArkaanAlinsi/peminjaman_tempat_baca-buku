import { cn } from '@/lib/utils';

export function MemberStatus({ status }: { status: string }) {
    return <span className={cn('inline-flex rounded-full px-2 py-0.5 text-xs font-medium', status === 'active' ? 'bg-success/12 text-success' : 'bg-destructive/12 text-destructive')}>{status === 'active' ? 'Aktif' : 'Ditangguhkan'}</span>;
}

export const roleLabel = (r: string) => (r === 'admin' ? 'Admin' : 'Anggota');
