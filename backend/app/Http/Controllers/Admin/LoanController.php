<?php

namespace App\Http\Controllers\Admin;

use App\Enums\CopyStatus;
use App\Enums\LoanStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\LoanResource;
use App\Models\Loan;
use App\Services\LoanService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;
use Symfony\Component\HttpFoundation\StreamedResponse;

class LoanController extends Controller
{
    public function __construct(private LoanService $loans) {}

    public function index(Request $request): Response
    {
        $filters = $this->filters($request);

        return Inertia::render('admin/loans', [
            'loans' => LoanResource::collection($this->query($filters)->paginate(25)->withQueryString()),
            'filters' => ['status' => $filters['status'] ?? '', 'q' => $filters['q'] ?? ''],
            'counts' => Loan::query()->selectRaw('status, count(*) as total')->groupBy('status')->pluck('total', 'status'),
            'statuses' => collect(LoanStatus::cases())->map(fn ($s) => ['value' => $s->value, 'label' => $s->label()]),
        ]);
    }

    public function export(Request $request): StreamedResponse
    {
        $query = $this->query($this->filters($request));

        return response()->streamDownload(function () use ($query) {
            $out = fopen('php://output', 'w');
            fputcsv($out, ['ID', 'Anggota', 'Email', 'Buku', 'Eksemplar', 'Status', 'Diminta', 'Dipinjam', 'Jatuh tempo', 'Dikembalikan']);
            $query->chunk(500, function ($loans) use ($out) {
                foreach ($loans as $l) {
                    fputcsv($out, [
                        $l->id, $l->user?->name, $l->user?->email, $l->book?->title, $l->copy?->code, $l->status->label(),
                        $l->requested_at?->format('Y-m-d H:i'), $l->borrowed_at?->format('Y-m-d'), $l->due_at?->format('Y-m-d'), $l->returned_at?->format('Y-m-d'),
                    ]);
                }
            });
            fclose($out);
        }, 'peminjaman-'.now()->format('Ymd-His').'.csv', ['Content-Type' => 'text/csv']);
    }

    public function approve(Request $request, Loan $loan): RedirectResponse
    {
        $this->loans->approve($loan, $request->user());

        return back()->with('success', 'Disetujui. Eksemplar disiapkan untuk diambil.');
    }

    public function reject(Request $request, Loan $loan): RedirectResponse
    {
        $data = $request->validate(['reason' => ['required', 'string', 'max:500']]);
        $this->loans->reject($loan, $request->user(), $data['reason']);

        return back()->with('success', 'Permintaan ditolak dan anggota sudah diberi tahu.');
    }

    public function handOver(Request $request, Loan $loan): RedirectResponse
    {
        $this->loans->handOver($loan, $request->user());

        return back()->with('success', 'Buku diserahkan. Masa pinjam dimulai hari ini.');
    }

    public function confirmReturn(Request $request, Loan $loan): RedirectResponse
    {
        $data = $request->validate(['condition' => ['nullable', Rule::in(['available', 'maintenance', 'lost'])]]);
        $this->loans->confirmReturn($loan, $request->user(), CopyStatus::from($data['condition'] ?? 'available'));

        return back()->with('success', 'Pengembalian dikonfirmasi. Stok diperbarui.');
    }

    public function cancel(Request $request, Loan $loan): RedirectResponse
    {
        $this->loans->cancel($loan, $request->user());

        return back()->with('success', 'Peminjaman dibatalkan.');
    }

    private function filters(Request $request): array
    {
        return $request->validate([
            'status' => ['nullable', Rule::enum(LoanStatus::class)],
            'q' => ['nullable', 'string', 'max:100'],
        ]);
    }

    private function query(array $filters)
    {
        $query = Loan::query()->with(['book.authors', 'user', 'copy'])->latest('requested_at');
        if (! empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }
        if (! empty($filters['q'])) {
            $like = '%'.mb_strtolower($filters['q']).'%';
            $query->where(fn ($q) => $q
                ->whereHas('user', fn ($u) => $u->whereRaw('lower(name) like ?', [$like])->orWhereRaw('lower(email) like ?', [$like]))
                ->orWhereHas('book', fn ($b) => $b->whereRaw('lower(title) like ?', [$like]))
                ->orWhereHas('copy', fn ($c) => $c->whereRaw('lower(code) like ?', [$like])));
        }

        return $query;
    }
}
