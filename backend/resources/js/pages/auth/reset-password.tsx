import { Seo } from '@/components/library/seo';
import { AuthField, authButton } from '@/components/public/auth-field';
import { Button } from '@/components/ui/button';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

type ResetPasswordForm = {
    token: string;
    email: string;
    password: string;
    password_confirmation: string;
};

export default function ResetPassword({ token, email }: { token: string; email: string }) {
    const { data, setData, post, processing, errors, reset } = useForm<Required<ResetPasswordForm>>({ token, email, password: '', password_confirmation: '' });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('password.store'), { onFinish: () => reset('password', 'password_confirmation') });
    };

    return (
        <AuthLayout title="Buat kata sandi baru" description="Pilih kata sandi baru untuk akun Anda.">
            <Seo title="Reset kata sandi" noindex />
            <form className="grid gap-5" onSubmit={submit}>
                <AuthField id="email" label="Email" type="email" autoComplete="email" value={data.email} readOnly onChange={(e) => setData('email', e.target.value)} error={errors.email} />
                <AuthField id="password" label="Kata sandi baru" type="password" required autoFocus autoComplete="new-password" value={data.password} onChange={(e) => setData('password', e.target.value)} error={errors.password} />
                <AuthField id="password_confirmation" label="Ulangi kata sandi baru" type="password" required autoComplete="new-password" value={data.password_confirmation} onChange={(e) => setData('password_confirmation', e.target.value)} error={errors.password_confirmation} />
                <Button type="submit" className={authButton} disabled={processing}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Simpan kata sandi
                </Button>
            </form>
        </AuthLayout>
    );
}
