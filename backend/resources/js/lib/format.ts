const dateFmt = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
const dateTimeFmt = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' });
const numberFmt = new Intl.NumberFormat('id-ID');
const relFmt = new Intl.RelativeTimeFormat('id-ID', { numeric: 'auto' });

export const formatDate = (iso: string | null | undefined) => (iso ? dateFmt.format(new Date(iso)) : '—');
export const formatDateTime = (iso: string | null | undefined) => (iso ? dateTimeFmt.format(new Date(iso)) : '—');
export const formatNumber = (n: number | null | undefined) => numberFmt.format(n ?? 0);

/** "3 hari lagi", "kemarin", "2 jam yang lalu" */
export function formatRelative(iso: string | null | undefined): string {
    if (!iso) return '—';
    const diff = new Date(iso).getTime() - Date.now();
    const abs = Math.abs(diff);
    const minute = 60_000, hour = 3_600_000, day = 86_400_000;
    if (abs < hour) return relFmt.format(Math.round(diff / minute), 'minute');
    if (abs < day) return relFmt.format(Math.round(diff / hour), 'hour');
    if (abs < 30 * day) return relFmt.format(Math.round(diff / day), 'day');
    return formatDate(iso);
}

/** Whole days until the date; negative when past. */
export function daysUntil(iso: string | null | undefined): number | null {
    if (!iso) return null;
    return Math.ceil((new Date(iso).getTime() - Date.now()) / 86_400_000);
}
