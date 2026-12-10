import DeleteUser from '@/components/delete-user';
import HeadingSmall from '@/components/heading-small';
import InputError from '@/components/input-error';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import SettingsLayout from '@/layouts/settings/layout';
import { type SharedData } from '@/types';
import { Transition } from '@headlessui/react';
import { Link, useForm, usePage } from '@inertiajs/react';
import { FormEventHandler } from 'react';

export default function Profile({ mustVerifyEmail, status }: { mustVerifyEmail: boolean; status?: string }) {
    const { auth } = usePage<SharedData>().props;

    const { data, setData, patch, errors, processing, recentlySuccessful } = useForm({
        name: auth.user?.name ?? '',
        email: auth.user?.email ?? '',
    });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        patch(route('profile.update'));
    };

    return (
        <SettingsLayout title="Pengaturan" description="Atur profil, kata sandi, dan tampilan aplikasi.">
            <Seo title="Profil" noindex />
            <div className="space-y-6">
                <HeadingSmall title="Informasi profil" description="Perbarui nama dan alamat email-mu." />

                <form onSubmit={submit} className="space-y-6">
                    <div className="grid gap-2">
                        <Label htmlFor="name">Nama</Label>
                        <Input id="name" className="h-11" value={data.name} onChange={(e) => setData('name', e.target.value)} required autoComplete="name" />
                        <InputError message={errors.name} />
                    </div>

                    <div className="grid gap-2">
                        <Label htmlFor="email">Email</Label>
                        <Input id="email" type="email" className="h-11" value={data.email} onChange={(e) => setData('email', e.target.value)} required autoComplete="username" />
                        <InputError message={errors.email} />
                    </div>

                    {mustVerifyEmail && auth.user && !auth.user.email_verified && (
                        <div>
                            <p className="text-sm">
                                Email-mu belum terverifikasi.{' '}
                                <Link href={route('verification.send')} method="post" as="button" className="rounded-md text-sm text-primary underline focus:ring-2 focus:outline-hidden">
                                    Kirim ulang email verifikasi.
                                </Link>
                            </p>
                            {status === 'verification-link-sent' && <p className="mt-2 text-sm font-medium text-success">Tautan verifikasi baru sudah dikirim ke emailmu.</p>}
                        </div>
                    )}

                    <div className="flex items-center gap-4">
                        <Button disabled={processing} className="h-11">
                            Simpan
                        </Button>
                        <Transition show={recentlySuccessful} enter="transition ease-in-out" enterFrom="opacity-0" leave="transition ease-in-out" leaveTo="opacity-0">
                            <p className="text-sm text-muted-foreground">Tersimpan</p>
                        </Transition>
                    </div>
                </form>
            </div>

            <DeleteUser />
        </SettingsLayout>
    );
}
