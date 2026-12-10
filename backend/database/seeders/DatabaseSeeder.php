<?php

namespace Database\Seeders;

use App\Models\LibrarySetting;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        foreach (LibrarySetting::DEFAULTS as $key => $value) {
            LibrarySetting::firstOrCreate(['key' => $key], ['value' => (string) $value]);
        }

        // Local development accounts only. Production admins are created with `php artisan library:admin`.
        if (app()->environment('local')) {
            User::firstOrCreate(['email' => 'admin@bukusiappinjam.test'], [
                'name' => 'Petugas Perpustakaan',
                'password' => 'password',
                'role' => 'admin',
                'email_verified_at' => now(),
            ]);
            User::firstOrCreate(['email' => 'anggota@bukusiappinjam.test'], [
                'name' => 'Sari Pembaca',
                'password' => 'password',
                'email_verified_at' => now(),
            ]);
        }

        $this->call(CatalogSeeder::class);
    }
}
