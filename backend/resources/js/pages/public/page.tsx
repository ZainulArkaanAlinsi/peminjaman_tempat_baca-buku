import { LoanStatusBadge } from '@/components/library/loan-status-badge';
import { Seo } from '@/components/library/seo';
import PublicLayout from '@/layouts/public-layout';
import type { LibraryRules, LoanStatus } from '@/types';
import { Link } from '@inertiajs/react';
import { ChevronDown, Clock, Mail, MapPin } from 'lucide-react';
import type { ReactNode } from 'react';

type PageKey = 'tentang' | 'kontak' | 'faq' | 'bantuan' | 'syarat' | 'privasi';
interface Props {
    page: PageKey;
    rules: LibraryRules;
    contact: { email: string | null; address: string | null; hours: string | null };
}

const A = 'font-medium text-primary underline-offset-4 hover:underline';
const H2 = 'mt-10 mb-3 font-serif text-2xl font-medium tracking-tight';

function Prose({ children }: { children: ReactNode }) {
    return <div className="space-y-4 text-base leading-relaxed text-foreground/85 [&_ol]:list-decimal [&_ol]:space-y-2 [&_ol]:pl-6 [&_ul]:list-disc [&_ul]:space-y-2 [&_ul]:pl-6">{children}</div>;
}

const STATUSES: { status: LoanStatus; label: string; text: string }[] = [
    { status: 'pending', label: 'Menunggu persetujuan', text: 'Permintaan terkirim, pustakawan belum memprosesnya. Anda masih bisa membatalkan.' },
    { status: 'approved', label: 'Siap diambil', text: 'Disetujui dan bukunya disiapkan. Ambil di perpustakaan sebelum batas waktu ambil.' },
    { status: 'borrowed', label: 'Dipinjam', text: 'Buku sudah Anda bawa. Perhatikan tanggal jatuh tempo.' },
    { status: 'return_requested', label: 'Menunggu pengembalian', text: 'Anda sudah mengajukan pengembalian. Serahkan buku ke perpustakaan untuk dikonfirmasi.' },
    { status: 'returned', label: 'Dikembalikan', text: 'Buku sudah diterima kembali. Pinjaman selesai.' },
    { status: 'overdue', label: 'Terlambat', text: 'Melewati jatuh tempo. Segera kembalikan agar bisa meminjam lagi.' },
    { status: 'rejected', label: 'Ditolak', text: 'Permintaan tidak disetujui. Alasannya tertulis di halaman pinjaman Anda.' },
    { status: 'cancelled', label: 'Dibatalkan', text: 'Permintaan dibatalkan sebelum buku diambil.' },
];

function Tentang() {
    return (
        <Prose>
            <p>Buku Siap Pinjam adalah perpustakaan digital sekaligus layanan peminjaman buku fisik. Anda bisa mencari buku, melihat stok eksemplar secara langsung, mengajukan pinjaman dari ponsel, lalu mengambilnya di perpustakaan.</p>
            <p>Sebagian koleksi juga tersedia untuk dibaca online setelah Anda masuk, tanpa perlu menunggu stok.</p>
            <h2 className={H2}>Yang kami pegang</h2>
            <ul>
                <li><strong>Stok jujur.</strong> Jumlah eksemplar yang tampil adalah jumlah yang benar-benar tersedia.</li>
                <li><strong>Proses jelas.</strong> Setiap pinjaman punya status yang bisa Anda pantau.</li>
                <li><strong>Data secukupnya.</strong> Kami hanya menyimpan yang dibutuhkan untuk meminjam. Lihat <Link href="/halaman/privasi" className={A}>kebijakan privasi</Link>.</li>
            </ul>
            <p>Mulai dari <Link href="/katalog" className={A}>katalog</Link> atau baca <Link href="/halaman/bantuan" className={A}>panduan meminjam</Link>.</p>
        </Prose>
    );
}

function Kontak({ contact }: { contact: Props['contact'] }) {
    const rows = [
        { icon: Mail, label: 'Email', value: contact.email, href: contact.email ? `mailto:${contact.email}` : undefined },
        { icon: MapPin, label: 'Alamat', value: contact.address },
        { icon: Clock, label: 'Jam layanan', value: contact.hours },
    ].filter((r) => r.value);

    return (
        <div>
            <p className="text-base text-foreground/85">Ada pertanyaan soal pinjaman atau akun? Hubungi kami lewat kanal di bawah. Untuk pertanyaan umum, cek dulu <Link href="/halaman/faq" className={A}>FAQ</Link>.</p>
            {rows.length > 0 ? (
                <ul className="mt-8 divide-y divide-border/60 rounded-2xl bg-surface">
                    {rows.map((r) => (
                        <li key={r.label} className="flex items-start gap-4 p-5">
                            <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-accent text-accent-foreground"><r.icon className="size-5" aria-hidden /></span>
                            <div className="min-w-0">
                                <p className="text-sm text-muted-foreground">{r.label}</p>
                                {r.href ? <a href={r.href} className={`${A} break-words`}>{r.value}</a> : <p className="font-medium whitespace-pre-line">{r.value}</p>}
                            </div>
                        </li>
                    ))}
                </ul>
            ) : (
                <p className="mt-8 rounded-2xl bg-surface p-5 text-sm text-muted-foreground">Informasi kontak belum diisi. Silakan datang langsung ke perpustakaan.</p>
            )}
        </div>
    );
}

function Faq({ rules }: { rules: LibraryRules }) {
    const items = [
        { q: 'Apakah meminjam buku dikenai biaya?', a: 'Tidak ada biaya untuk meminjam. Anda hanya perlu membuat akun.' },
        { q: 'Berapa lama saya boleh meminjam?', a: `Lama pinjam ${rules.loan_days} hari sejak buku diserahkan kepada Anda.` },
        { q: 'Berapa buku yang boleh dipinjam sekaligus?', a: `Maksimal ${rules.max_active_loans} pinjaman aktif pada satu waktu. Pinjaman yang sudah dikembalikan tidak dihitung.` },
        { q: 'Setelah pinjaman disetujui, kapan saya harus mengambil buku?', a: `Ambil dalam ${rules.pickup_days} hari. Lewat dari itu, permintaan bisa dibatalkan dan buku dilepas untuk anggota lain.` },
        { q: 'Bagaimana cara mengembalikan buku?', a: 'Buka halaman Pinjaman saya, pilih Ajukan pengembalian, lalu serahkan bukunya ke perpustakaan. Pinjaman selesai setelah pustakawan mengonfirmasi.' },
        { q: 'Buku yang saya cari stoknya habis. Apa yang bisa dilakukan?', a: 'Cek lagi beberapa hari kemudian, atau lihat buku serupa di bagian bawah halaman buku. Sebagian buku juga bisa dibaca online.' },
        { q: 'Bagaimana cara membaca buku online?', a: 'Masuk ke akun, buka buku yang menampilkan tombol Baca online, lalu mulai membaca. Posisi bacaan Anda tersimpan.' },
        { q: 'Saya lupa kata sandi.', a: 'Pilih Lupa kata sandi di halaman masuk. Kami kirim tautan untuk membuat kata sandi baru ke email Anda.' },
    ];
    return (
        <div className="divide-y divide-border/60 border-y border-border/60">
            {items.map((it) => (
                <details key={it.q} className="group py-1">
                    <summary className="flex min-h-14 cursor-pointer list-none items-center justify-between gap-4 rounded-lg py-3 text-base font-medium [&::-webkit-details-marker]:hidden">
                        {it.q}
                        <ChevronDown className="size-5 shrink-0 text-muted-foreground transition-transform group-open:rotate-180" aria-hidden />
                    </summary>
                    <p className="pb-4 text-foreground/80">{it.a}</p>
                </details>
            ))}
        </div>
    );
}

function Bantuan({ rules }: { rules: LibraryRules }) {
    return (
        <>
            <Prose>
                <p>Meminjam di sini terdiri dari beberapa langkah singkat.</p>
                <ol>
                    <li><strong>Buat akun atau masuk.</strong> Anda perlu akun untuk mengajukan pinjaman.</li>
                    <li><strong>Pilih buku</strong> di <Link href="/katalog" className={A}>katalog</Link> dan pastikan ada eksemplar yang tersedia.</li>
                    <li><strong>Ajukan pinjaman.</strong> Tekan Pinjam buku dan konfirmasi. Maksimal {rules.max_active_loans} pinjaman aktif.</li>
                    <li><strong>Tunggu persetujuan.</strong> Anda mendapat notifikasi saat bukunya siap.</li>
                    <li><strong>Ambil di perpustakaan</strong> dalam {rules.pickup_days} hari. Lama pinjam {rules.loan_days} hari sejak diserahkan.</li>
                    <li><strong>Kembalikan.</strong> Ajukan pengembalian dari halaman Pinjaman saya, lalu serahkan bukunya.</li>
                </ol>
            </Prose>
            <h2 className={H2}>Arti status pinjaman</h2>
            <ul className="divide-y divide-border/60 rounded-2xl bg-surface">
                {STATUSES.map((s) => (
                    <li key={s.status} className="flex flex-col gap-2 p-4 sm:flex-row sm:items-start sm:gap-6">
                        <div className="sm:w-52 sm:shrink-0"><LoanStatusBadge status={s.status} label={s.label} /></div>
                        <p className="text-sm text-foreground/80">{s.text}</p>
                    </li>
                ))}
            </ul>
            <p className="mt-8 text-sm text-muted-foreground">Masih bingung? Lihat <Link href="/halaman/faq" className={A}>FAQ</Link> atau <Link href="/halaman/kontak" className={A}>hubungi kami</Link>.</p>
        </>
    );
}

function Syarat({ rules }: { rules: LibraryRules }) {
    return (
        <Prose>
            <p>Dengan membuat akun dan memakai layanan ini, Anda menyetujui ketentuan berikut.</p>
            <h2 className={H2}>Akun</h2>
            <ul>
                <li>Gunakan nama dan email yang benar, dan jaga kerahasiaan kata sandi Anda.</li>
                <li>Satu orang satu akun. Anda bertanggung jawab atas aktivitas di akun Anda.</li>
            </ul>
            <h2 className={H2}>Peminjaman</h2>
            <ul>
                <li>Lama pinjam {rules.loan_days} hari, maksimal {rules.max_active_loans} pinjaman aktif sekaligus.</li>
                <li>Buku yang disetujui harus diambil dalam {rules.pickup_days} hari, jika tidak permintaan dapat dibatalkan.</li>
                <li>Kembalikan buku sebelum jatuh tempo dan dalam kondisi baik. Buku yang rusak atau hilang dapat dikenai penggantian sesuai kebijakan perpustakaan.</li>
                <li>Pustakawan berhak menolak permintaan, misalnya karena pinjaman terlambat yang belum diselesaikan.</li>
            </ul>
            <h2 className={H2}>Konten dan bacaan online</h2>
            <ul>
                <li>Buku digital hanya untuk dibaca pribadi. Dilarang menyalin, menyebarkan, atau menjualnya kembali.</li>
                <li>Ulasan harus sopan dan relevan. Ulasan yang melanggar dapat disembunyikan.</li>
            </ul>
            <h2 className={H2}>Perubahan</h2>
            <p>Ketentuan ini dapat diperbarui. Perubahan penting akan diumumkan di situs ini.</p>
        </Prose>
    );
}

function Privasi() {
    return (
        <Prose>
            <p>Kami menyimpan data seminimal mungkin agar layanan bisa berjalan.</p>
            <h2 className={H2}>Data yang kami simpan</h2>
            <ul>
                <li>Nama dan alamat email Anda.</li>
                <li>Riwayat pinjaman, favorit, ulasan, dan posisi bacaan online.</li>
                <li>Data teknis dasar seperti sesi masuk, agar akun Anda tetap aman.</li>
            </ul>
            <h2 className={H2}>Untuk apa data dipakai</h2>
            <ul>
                <li>Memproses dan memantau pinjaman, serta mengirim notifikasi terkait pinjaman.</li>
                <li>Menjaga keamanan akun dan mencegah penyalahgunaan.</li>
            </ul>
            <p><strong>Kami tidak menjual data Anda</strong> dan tidak membagikannya kepada pihak ketiga untuk iklan.</p>
            <h2 className={H2}>Hak Anda</h2>
            <ul>
                <li>Ubah nama, email, atau kata sandi kapan saja di pengaturan akun.</li>
                <li>Hapus akun Anda lewat menu pengaturan. Data pribadi Anda akan dihapus, kecuali yang wajib dipertahankan untuk catatan peminjaman yang belum selesai.</li>
            </ul>
            <p>Pertanyaan soal data? <Link href="/halaman/kontak" className={A}>Hubungi kami</Link>.</p>
        </Prose>
    );
}

const META: Record<PageKey, { title: string; lead: string }> = {
    tentang: { title: 'Tentang kami', lead: 'Perpustakaan yang bisa Anda jelajahi dari mana saja.' },
    kontak: { title: 'Kontak', lead: 'Kami siap membantu.' },
    faq: { title: 'Pertanyaan umum', lead: 'Jawaban singkat untuk hal yang sering ditanyakan.' },
    bantuan: { title: 'Cara meminjam', lead: 'Dari memilih buku sampai mengembalikannya.' },
    syarat: { title: 'Syarat dan ketentuan', lead: 'Aturan sederhana agar semua anggota bisa meminjam dengan adil.' },
    privasi: { title: 'Kebijakan privasi', lead: 'Data apa yang kami simpan dan bagaimana kami menjaganya.' },
};

export default function StaticPage({ page, rules, contact }: Props) {
    const meta = META[page];
    return (
        <PublicLayout>
            <Seo title={meta.title} description={meta.lead} />
            <div className="mx-auto max-w-2xl px-5 pt-10 pb-16 sm:px-8 sm:pt-16">
                <h1 className="font-serif text-4xl leading-tight font-medium tracking-tight text-balance sm:text-5xl">{meta.title}</h1>
                <p className="mt-3 mb-10 text-lg text-muted-foreground text-balance">{meta.lead}</p>
                {page === 'tentang' && <Tentang />}
                {page === 'kontak' && <Kontak contact={contact} />}
                {page === 'faq' && <Faq rules={rules} />}
                {page === 'bantuan' && <Bantuan rules={rules} />}
                {page === 'syarat' && <Syarat rules={rules} />}
                {page === 'privasi' && <Privasi />}
            </div>
        </PublicLayout>
    );
}
