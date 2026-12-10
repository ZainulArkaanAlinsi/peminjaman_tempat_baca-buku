<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class AuditController extends Controller
{
    private const LABELS = [
        'loan.approved' => 'menyetujui peminjaman', 'loan.rejected' => 'menolak peminjaman',
        'loan.borrowed' => 'menyerahkan buku', 'loan.returned' => 'mengonfirmasi pengembalian',
        'loan.cancelled' => 'membatalkan peminjaman', 'book.created' => 'menambah buku',
        'book.updated' => 'mengubah buku', 'book.deleted' => 'mengarsipkan buku', 'book.restored' => 'memulihkan buku',
        'copy.added' => 'menambah eksemplar', 'copy.updated' => 'mengubah eksemplar', 'copy.deleted' => 'menghapus eksemplar',
        'member.updated' => 'mengubah akun anggota', 'review.hidden' => 'menyembunyikan ulasan',
        'review.shown' => 'menampilkan ulasan', 'review.deleted' => 'menghapus ulasan', 'settings.updated' => 'mengubah pengaturan',
    ];

    public function __invoke(Request $request): Response
    {
        $action = $request->query('action');

        return Inertia::render('admin/audit', [
            'logs' => AuditLog::query()->with('actor:id,name')
                ->when($action, fn ($q) => $q->where('action', $action))
                ->latest('created_at')->paginate(40)->withQueryString()
                ->through(fn ($l) => self::present($l)),
            'actions' => collect(self::LABELS)->map(fn ($label, $value) => ['value' => $value, 'label' => $label])->values(),
            'filters' => ['action' => $action ?? ''],
        ]);
    }

    public static function present(AuditLog $log): array
    {
        return [
            'id' => $log->id,
            'actor' => $log->actor?->name ?? 'Sistem',
            'action' => $log->action,
            'label' => self::LABELS[$log->action] ?? str_replace(['.', '_'], ' ', $log->action),
            'subject' => $log->meta['title'] ?? $log->meta['name'] ?? $log->meta['code'] ?? ($log->subject_type ? class_basename($log->subject_type).' #'.$log->subject_id : null),
            'meta' => $log->meta,
            'created_at' => $log->created_at?->toIso8601String(),
        ];
    }
}
