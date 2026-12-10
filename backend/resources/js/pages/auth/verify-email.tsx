import { Seo } from '@/components/library/seo';
import { authButton } from '@/components/public/auth-field';
import TextLink from '@/components/text-link';
import { Button } from '@/components/ui/button';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

export default function VerifyEmail({ status }: { status?: string }) {
    const { post, processing } = useForm({});

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('verification.send'));
    };

    return (
        <AuthLayout title="Verifikasi email" description="Kami sudah mengirim tautan verifikasi ke email Anda. Klik tautan itu untuk mengaktifkan akun.">
            <Seo title="Verifikasi email" noindex />
            {status === 'verification-link-sent' && (
                <p role="status" className="mb-5 rounded-xl bg-accent px-4 py-3 text-sm text-accent-foreground">Tautan verifikasi baru sudah dikirim ke email yang Anda daftarkan.</p>
            )}

            <form onSubmit={submit} className="grid gap-5">
                <Button type="submit" disabled={processing} variant="secondary" className={authButton}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Kirim ulang email verifikasi
                </Button>
                <TextLink href={route('logout')} method="post" as="button" className="mx-auto inline-flex min-h-11 items-center text-sm">
                    Keluar
                </TextLink>
            </form>
        </AuthLayout>
    );
}
