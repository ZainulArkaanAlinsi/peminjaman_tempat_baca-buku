import { ConfirmDialog, ErrorText, Panel, TAP } from '@/components/admin/common';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import AdminLayout from '@/layouts/admin-layout';
import { useForm } from '@inertiajs/react';
import { useState, type FormEvent } from 'react';

interface Settings {
    max_active_loans: number;
    loan_days: number;
    pickup_days: number;
    reminder_days_before: number;
}

const FIELDS: { key: keyof Settings; label: string; unit: string; help: string; min: number; max: number }[] = [
    { key: 'max_active_loans', label: 'Maksimal pinjaman aktif', unit: 'buku', help: 'Batas buku yang boleh dipinjam satu anggota sekaligus (1–20).', min: 1, max: 20 },
    { key: 'loan_days', label: 'Lama peminjaman', unit: 'hari', help: 'Jarak dari buku diserahkan sampai jatuh tempo (1–90).', min: 1, max: 90 },
    { key: 'pickup_days', label: 'Batas pengambilan', unit: 'hari', help: 'Setelah disetujui, anggota punya waktu segini untuk mengambil buku (1–14).', min: 1, max: 14 },
    { key: 'reminder_days_before', label: 'Pengingat jatuh tempo', unit: 'hari sebelumnya', help: 'Notifikasi dikirim sekian hari sebelum jatuh tempo. Isi 0 untuk mematikan (0–14).', min: 0, max: 14 },
];

export default function SettingsPage({ settings }: { settings: Settings }) {
    const form = useForm<Record<keyof Settings, string>>({
        max_active_loans: String(settings.max_active_loans),
        loan_days: String(settings.loan_days),
        pickup_days: String(settings.pickup_days),
        reminder_days_before: String(settings.reminder_days_before),
    });
    const [confirm, setConfirm] = useState(false);
    const dirty = FIELDS.some((f) => form.data[f.key] !== String(settings[f.key]));

    const submit = (e: FormEvent) => {
        e.preventDefault();
        if (dirty) setConfirm(true);
    };

    return (
        <AdminLayout title="Pengaturan" description="Aturan peminjaman yang berlaku untuk semua anggota.">
            <form onSubmit={submit} className="max-w-2xl space-y-6">
                <Panel title="Aturan peminjaman" description="Perubahan berlaku untuk peminjaman berikutnya, bukan yang sudah berjalan.">
                    <div className="space-y-5">
                        {FIELDS.map((f) => (
                            <div key={f.key} className="grid gap-1.5">
                                <Label htmlFor={f.key}>{f.label}</Label>
                                <div className="flex items-center gap-2">
                                    <Input id={f.key} type="number" inputMode="numeric" min={f.min} max={f.max} value={form.data[f.key]} onChange={(e) => form.setData(f.key, e.target.value)} className="h-11 w-28 tabular md:h-10" />
                                    <span className="text-sm text-muted-foreground">{f.unit}</span>
                                </div>
                                <p className="text-xs text-muted-foreground">{f.help}</p>
                                <ErrorText message={form.errors[f.key]} />
                            </div>
                        ))}
                    </div>
                </Panel>
                <div className="flex justify-end">
                    <Button type="submit" className={TAP} disabled={!dirty || form.processing}>
                        Simpan pengaturan
                    </Button>
                </div>
            </form>
            <ConfirmDialog
                open={confirm}
                onOpenChange={setConfirm}
                title="Simpan aturan baru?"
                description="Aturan baru berlaku untuk peminjaman berikutnya dan tercatat di log aktivitas."
                confirmLabel="Simpan"
                processing={form.processing}
                onConfirm={() => form.put(route('admin.settings.update'), { preserveScroll: true, onSuccess: () => setConfirm(false), onError: () => setConfirm(false) })}
            />
        </AdminLayout>
    );
}
