<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Cache;

class LibrarySetting extends Model
{
    protected $fillable = ['key', 'value'];

    public const DEFAULTS = [
        'max_active_loans' => 3,
        'loan_days' => 14,
        'pickup_days' => 3,
        'reminder_days_before' => 2,
    ];

    public static function int(string $key): int
    {
        return (int) (static::values()[$key] ?? static::DEFAULTS[$key]);
    }

    /** @return array<string, string|int> */
    public static function values(): array
    {
        return Cache::rememberForever('library_settings', function () {
            return array_merge(static::DEFAULTS, static::query()->pluck('value', 'key')->all());
        });
    }

    public static function put(string $key, string|int $value): void
    {
        static::query()->updateOrCreate(['key' => $key], ['value' => (string) $value]);
        Cache::forget('library_settings');
    }
}
