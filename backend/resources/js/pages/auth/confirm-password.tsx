import { Seo } from '@/components/library/seo';
import { AuthField, authButton } from '@/components/public/auth-field';
import { Button } from '@/components/ui/button';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

export default function ConfirmPassword() {
    const { data, setData, post, processing, errors, reset } = useForm<Required<{ password: string }>>({ password: '' });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('password.confirm'), { onFinish: () => reset('password') });
    };

    return (
        <AuthLayout title="Konfirmasi kata sandi" description="Ini area yang dilindungi. Masukkan kata sandi Anda untuk melanjutkan.">
            <Seo title="Konfirmasi kata sandi" noindex />
            <form className="grid gap-5" onSubmit={submit}>
                <AuthField id="password" label="Kata sandi" type="password" required autoFocus autoComplete="current-password" value={data.password} onChange={(e) => setData('password', e.target.value)} error={errors.password} />
                <Button type="submit" className={authButton} disabled={processing}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Konfirmasi
                </Button>
            </form>
        </AuthLayout>
    );
}
