<?php

namespace App\Notifications;

use App\Models\Loan;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class LoanUpdated extends Notification
{
    use Queueable;

    private const COPY = [
        'requested' => ['Permintaan pinjam terkirim', 'Permintaan untuk ":title" sudah kami terima. Kamu akan dikabari setelah petugas memeriksanya.'],
        'approved' => ['Buku siap diambil', '":title" sudah disiapkan. Ambil di meja layanan dalam :pickup hari.'],
        'rejected' => ['Permintaan ditolak', 'Permintaan untuk ":title" ditolak. Alasan: :reason'],
        'borrowed' => ['Selamat membaca', '":title" tercatat dipinjam. Kembalikan paling lambat :due.'],
        'due_soon' => ['Jatuh tempo sebentar lagi', '":title" perlu dikembalikan paling lambat :due.'],
        'overdue' => ['Peminjaman terlambat', '":title" melewati jatuh tempo :due. Kembalikan secepatnya.'],
        'returned' => ['Pengembalian dikonfirmasi', 'Terima kasih, ":title" sudah kami terima kembali.'],
        'cancelled' => ['Peminjaman dibatalkan', 'Peminjaman ":title" dibatalkan.'],
    ];

    public function __construct(public Loan $loan, public string $event) {}

    public function via(object $notifiable): array
    {
        $channels = ['database'];
        if (config('library.mail_notifications')) {
            $channels[] = 'mail';
        }

        return $channels;
    }

    /** @return array{0: string, 1: string} */
    public function texts(): array
    {
        [$title, $body] = self::COPY[$this->event];
        $body = strtr($body, [
            ':title' => $this->loan->book?->title ?? 'Buku',
            ':pickup' => (string) \App\Models\LibrarySetting::int('pickup_days'),
            ':reason' => $this->loan->rejection_reason ?: '-',
            ':due' => $this->loan->due_at?->locale('id')->translatedFormat('j F Y') ?? '-',
        ]);

        return [$title, $body];
    }

    public function toArray(object $notifiable): array
    {
        [$title, $body] = $this->texts();

        return [
            'event' => $this->event,
            'title' => $title,
            'body' => $body,
            'loan_id' => $this->loan->id,
            'book_slug' => $this->loan->book?->slug,
        ];
    }

    public function toMail(object $notifiable): MailMessage
    {
        [$title, $body] = $this->texts();

        return (new MailMessage)
            ->subject($title)
            ->greeting('Halo, '.$notifiable->name)
            ->line($body)
            ->action('Lihat peminjaman', url('/akun/peminjaman'));
    }
}
