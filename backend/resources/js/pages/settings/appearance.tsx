import AppearanceTabs from '@/components/appearance-tabs';
import HeadingSmall from '@/components/heading-small';
import { Seo } from '@/components/library/seo';
import SettingsLayout from '@/layouts/settings/layout';

export default function Appearance() {
    return (
        <SettingsLayout title="Pengaturan" description="Atur profil, kata sandi, dan tampilan aplikasi.">
            <Seo title="Tampilan" noindex />
            <div className="space-y-6">
                <HeadingSmall title="Tampilan" description="Pilih tema terang, gelap, atau ikuti pengaturan perangkatmu." />
                <AppearanceTabs />
            </div>
        </SettingsLayout>
    );
}
