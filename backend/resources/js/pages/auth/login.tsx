import { Seo } from '@/components/library/seo';
import { AuthField, authButton } from '@/components/public/auth-field';
import TextLink from '@/components/text-link';
import { Button } from '@/components/ui/button';
import { Checkbox } from '@/components/ui/checkbox';
import { Label } from '@/components/ui/label';
import AuthLayout from '@/layouts/auth-layout';
import { useForm } from '@inertiajs/react';
import { LoaderCircle } from 'lucide-react';
import { FormEventHandler } from 'react';

type LoginForm = {
    email: string;
    password: string;
    remember: boolean;
};

export default function Login({ status, canResetPassword }: { status?: string; canResetPassword: boolean }) {
    const { data, setData, post, processing, errors, reset } = useForm<Required<LoginForm>>({ email: '', password: '', remember: false });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('login'), { onFinish: () => reset('password') });
    };

    return (
        <AuthLayout title="Masuk" description="Masuk untuk meminjam buku dan melihat status pinjaman Anda.">
            <Seo title="Masuk" noindex />
            {status && <p role="status" className="mb-5 rounded-xl bg-accent px-4 py-3 text-sm text-accent-foreground">{status}</p>}

            <form className="grid gap-5" onSubmit={submit}>
                <AuthField id="email" label="Email" type="email" required autoFocus autoComplete="email" inputMode="email" value={data.email} onChange={(e) => setData('email', e.target.value)} placeholder="nama@email.com" error={errors.email} />
                <AuthField
                    id="password"
                    label="Kata sandi"
                    type="password"
                    required
                    autoComplete="current-password"
                    value={data.password}
                    onChange={(e) => setData('password', e.target.value)}
                    error={errors.password}
                    aside={canResetPassword ? <TextLink href={route('password.request')} className="inline-flex min-h-11 items-center text-sm">Lupa kata sandi?</TextLink> : undefined}
                />

                <div className="flex min-h-11 items-center gap-3">
                    <Checkbox id="remember" name="remember" checked={data.remember} onCheckedChange={(v) => setData('remember', v === true)} className="size-5 rounded-md" />
                    <Label htmlFor="remember" className="text-sm font-normal">Ingat saya di perangkat ini</Label>
                </div>

                <Button type="submit" className={authButton} disabled={processing}>
                    {processing && <LoaderCircle className="animate-spin" aria-hidden />}
                    Masuk
                </Button>
            </form>

            <p className="mt-8 text-center text-sm text-muted-foreground">
                Belum punya akun? <TextLink href={route('register')} className="inline-flex min-h-11 items-center">Buat akun</TextLink>
            </p>
        </AuthLayout>
    );
}
