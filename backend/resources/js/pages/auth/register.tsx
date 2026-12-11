import { Seo } from '@/components/library/seo';
import { AuthField, authButton } from '@/components/public/auth-field';
import TextLink from '@/components/text-link';
import { Button } from '@/components/ui/button';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

type RegisterForm = {
    name: string;
    email: string;
    password: string;
    password_confirmation: string;
};

export default function Register() {
    const { data, setData, post, processing, errors, reset } = useForm<Required<RegisterForm>>({ name: '', email: '', password: '', password_confirmation: '' });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('register'), { onFinish: () => reset('password', 'password_confirmation') });
    };

    return (
        <AuthLayout title="Buat akun" description="Gratis. Cukup nama dan email untuk mulai meminjam buku.">
            <Seo title="Buat akun" noindex />
            <form className="grid gap-5" onSubmit={submit}>
                <AuthField id="name" label="Nama lengkap" required autoFocus autoComplete="name" value={data.name} onChange={(e) => setData('name', e.target.value)} disabled={processing} error={errors.name} />
                <AuthField id="email" label="Email" type="email" required autoComplete="email" inputMode="email" value={data.email} onChange={(e) => setData('email', e.target.value)} disabled={processing} placeholder="nama@email.com" error={errors.email} />
                <AuthField id="password" label="Kata sandi" type="password" required autoComplete="new-password" value={data.password} onChange={(e) => setData('password', e.target.value)} disabled={processing} error={errors.password} />
                <AuthField id="password_confirmation" label="Ulangi kata sandi" type="password" required autoComplete="new-password" value={data.password_confirmation} onChange={(e) => setData('password_confirmation', e.target.value)} disabled={processing} error={errors.password_confirmation} />

                <Button type="submit" className={authButton} disabled={processing}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Buat akun
                </Button>
            </form>

            <p className="mt-8 text-center text-sm text-muted-foreground">
                Sudah punya akun? <TextLink href={route('login')} className="inline-flex min-h-11 items-center font-semibold">Masuk</TextLink>
            </p>
        </AuthLayout>
    );
}
