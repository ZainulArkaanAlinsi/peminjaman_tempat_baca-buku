<?php

use App\Services\LoanService;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('loans:maintain', function (LoanService $loans) {
    $overdue = $loans->markOverdue();
    $reminded = $loans->sendDueReminders();
    $expired = $loans->expireUnclaimed();
    $this->info("overdue={$overdue} reminded={$reminded} expired={$expired}");
})->purpose('Mark overdue loans, send due reminders and expire unclaimed approvals');

Schedule::command('loans:maintain')->hourly();

Artisan::command('library:admin {email} {--name=Petugas Perpustakaan}', function (string $email) {
    $password = $this->secret('Kata sandi (min. 8 karakter)');
    if (! is_string($password) || strlen($password) < 8) {
        $this->error('Kata sandi minimal 8 karakter.');

        return 1;
    }
    $user = \App\Models\User::updateOrCreate(['email' => mb_strtolower($email)], [
        'name' => $this->option('name'),
        'password' => $password,
        'role' => 'admin',
        'status' => 'active',
        'email_verified_at' => now(),
    ]);
    $this->info("Admin siap: {$user->email}");
})->purpose('Create or promote a library admin account');

Artisan::command('library:bootstrap {--min=40}', function () {
    // Idempotent first-boot setup: default settings always, catalogue import only while the catalogue is still small.
    foreach (\App\Models\LibrarySetting::DEFAULTS as $key => $value) {
        \App\Models\LibrarySetting::firstOrCreate(['key' => $key], ['value' => (string) $value]);
    }
    foreach (\App\Models\User::whereIn('email', config('library.admin_emails'))->where('role', '!=', 'admin')->get() as $user) {
        $user->forceFill(['role' => 'admin', 'email_verified_at' => $user->email_verified_at ?? now()])->save();
        \App\Models\AuditLog::record('member.promoted', $user, ['source' => 'LIBRARY_ADMIN_EMAILS']);
        $this->info("Promoted to admin: user #{$user->id}");
    }
    if (\App\Models\Book::withTrashed()->count() >= (int) $this->option('min')) {
        $this->info('Catalogue already seeded.');

        return 0;
    }
    $this->call('db:seed', ['--class' => 'Database\\Seeders\\CatalogSeeder', '--force' => true]);
})->purpose('Seed default settings and the starter catalogue on an empty database');
