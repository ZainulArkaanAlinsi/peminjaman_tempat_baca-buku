<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\LibrarySetting;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class SettingsController extends Controller
{
    public function edit(): Response
    {
        return Inertia::render('admin/settings', [
            'settings' => collect(LibrarySetting::DEFAULTS)->keys()->mapWithKeys(fn ($k) => [$k => LibrarySetting::int($k)]),
        ]);
    }

    public function update(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'max_active_loans' => ['required', 'integer', 'between:1,20'],
            'loan_days' => ['required', 'integer', 'between:1,90'],
            'pickup_days' => ['required', 'integer', 'between:1,14'],
            'reminder_days_before' => ['required', 'integer', 'between:0,14'],
        ]);
        foreach ($data as $key => $value) {
            LibrarySetting::put($key, $value);
        }
        AuditLog::record('settings.updated', null, $data);

        return back()->with('success', 'Aturan peminjaman diperbarui. Berlaku untuk peminjaman berikutnya.');
    }
}
