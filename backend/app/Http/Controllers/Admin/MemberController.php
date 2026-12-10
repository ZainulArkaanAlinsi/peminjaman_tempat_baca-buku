<?php

namespace App\Http\Controllers\Admin;

use App\Enums\LoanStatus;
use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Http\Resources\LoanResource;
use App\Http\Resources\UserResource;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class MemberController extends Controller
{
    public function index(Request $request): Response
    {
        $filters = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'status' => ['nullable', Rule::in(['active', 'suspended'])],
            'role' => ['nullable', Rule::enum(UserRole::class)],
        ]);

        $query = User::query()
            ->withCount([
                'loans as active_loans' => fn ($q) => $q->active(),
                'loans as overdue_loans' => fn ($q) => $q->where('status', LoanStatus::Overdue->value),
                'loans as total_loans',
            ])
            ->latest('id');
        if (! empty($filters['q'])) {
            $like = '%'.mb_strtolower($filters['q']).'%';
            $query->where(fn ($q) => $q->whereRaw('lower(name) like ?', [$like])->orWhereRaw('lower(email) like ?', [$like]));
        }
        foreach (['status', 'role'] as $key) {
            if (! empty($filters[$key])) {
                $query->where($key, $filters[$key]);
            }
        }

        return Inertia::render('admin/members/index', [
            'members' => $query->paginate(25)->withQueryString()->through(fn (User $u) => [
                ...(new UserResource($u))->resolve(),
                'active_loans' => $u->active_loans,
                'overdue_loans' => $u->overdue_loans,
                'total_loans' => $u->total_loans,
            ]),
            'filters' => ['q' => $filters['q'] ?? '', 'status' => $filters['status'] ?? '', 'role' => $filters['role'] ?? ''],
        ]);
    }

    public function show(User $user): Response
    {
        return Inertia::render('admin/members/show', [
            'member' => (new UserResource($user))->resolve(),
            'loans' => LoanResource::collection($user->loans()->with(['book.authors', 'copy', 'user'])->latest('requested_at')->paginate(20)),
            'counts' => [
                'active' => $user->loans()->active()->count(),
                'returned' => $user->loans()->where('status', LoanStatus::Returned->value)->count(),
                'overdue' => $user->loans()->where('status', LoanStatus::Overdue->value)->count(),
                'reviews' => $user->reviews()->count(),
            ],
        ]);
    }

    public function update(Request $request, User $user): RedirectResponse
    {
        $data = $request->validate([
            'status' => ['required', Rule::in(['active', 'suspended'])],
            'role' => ['required', Rule::enum(UserRole::class)],
        ]);
        if ($user->is($request->user()) && ($data['role'] !== 'admin' || $data['status'] !== 'active')) {
            return back()->with('error', 'Kamu tidak bisa menonaktifkan atau menurunkan peran akunmu sendiri.');
        }
        $user->update($data);
        if ($data['status'] === 'suspended') {
            $user->tokens()->delete();
        }
        AuditLog::record('member.updated', $user, $data);

        return back()->with('success', 'Akun anggota diperbarui.');
    }
}
