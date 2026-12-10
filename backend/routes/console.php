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
