import { Seo } from '@/components/library/seo';
import { AuthField, authButton } from '@/components/public/auth-field';
import TextLink from '@/components/text-link';
import { Button } from '@/components/ui/button';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

export default function ForgotPassword({ status }: { status?: string }) {
    const { data, setData, post, processing, errors } = useForm<Required<{ email: string }>>({ email: '' });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('password.email'));
    };

    return (
        <AuthLayout title="Lupa kata sandi?" description="Masukkan email akun Anda. Kami kirim tautan untuk membuat kata sandi baru.">
            <Seo title="Lupa kata sandi" noindex />
            {status && <p role="status" className="mb-5 rounded-xl bg-accent px-4 py-3 text-sm text-accent-foreground">{status}</p>}

            <form className="grid gap-5" onSubmit={submit}>
                <AuthField id="email" label="Email" type="email" required autoFocus autoComplete="email" inputMode="email" value={data.email} onChange={(e) => setData('email', e.target.value)} placeholder="nama@email.com" error={errors.email} />
                <Button type="submit" className={authButton} disabled={processing}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Kirim tautan reset
                </Button>
            </form>

            <p className="mt-8 text-center text-sm text-muted-foreground">
                Ingat kata sandinya? <TextLink href={route('login')}>Kembali masuk</TextLink>
            </p>
        </AuthLayout>
    );
}
