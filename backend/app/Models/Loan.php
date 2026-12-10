<?php

namespace App\Models;

use App\Enums\LoanStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Loan extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id', 'book_id', 'book_copy_id', 'status', 'requested_at', 'approved_at', 'borrowed_at',
        'due_at', 'return_requested_at', 'returned_at', 'cancelled_at', 'reminded_at',
        'rejection_reason', 'member_note', 'processed_by',
    ];

    protected function casts(): array
    {
        return [
            'status' => LoanStatus::class,
            'requested_at' => 'datetime',
            'approved_at' => 'datetime',
            'borrowed_at' => 'datetime',
            'due_at' => 'datetime',
            'return_requested_at' => 'datetime',
            'returned_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'reminded_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function book(): BelongsTo
    {
        return $this->belongsTo(Book::class)->withTrashed();
    }

    public function copy(): BelongsTo
    {
        return $this->belongsTo(BookCopy::class, 'book_copy_id');
    }

    public function processor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'processed_by');
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->whereIn('status', LoanStatus::values(LoanStatus::active()));
    }

    public function scopeStatus(Builder $query, LoanStatus ...$statuses): Builder
    {
        return $query->whereIn('status', LoanStatus::values($statuses));
    }

    public function isLate(): bool
    {
        return $this->due_at !== null && $this->returned_at === null && $this->due_at->isPast();
    }
}
