<?php

namespace App\Enums;

enum LoanStatus: string
{
    case Pending = 'pending';
    case Approved = 'approved';
    case Rejected = 'rejected';
    case Borrowed = 'borrowed';
    case Overdue = 'overdue';
    case ReturnRequested = 'return_requested';
    case Returned = 'returned';
    case Cancelled = 'cancelled';

    /** Statuses that count against the member's loan limit. */
    public static function active(): array
    {
        return [self::Pending, self::Approved, self::Borrowed, self::Overdue, self::ReturnRequested];
    }

    /** Statuses in which a physical copy is held for the loan. */
    public static function holdingCopy(): array
    {
        return [self::Approved, self::Borrowed, self::Overdue, self::ReturnRequested];
    }

    /** @return list<self> */
    public function allowedNext(): array
    {
        return match ($this) {
            self::Pending => [self::Approved, self::Rejected, self::Cancelled],
            self::Approved => [self::Borrowed, self::Cancelled],
            self::Borrowed => [self::ReturnRequested, self::Returned, self::Overdue],
            self::Overdue => [self::ReturnRequested, self::Returned],
            self::ReturnRequested => [self::Returned],
            self::Rejected, self::Returned, self::Cancelled => [],
        };
    }

    public function canTransitionTo(self $next): bool
    {
        return in_array($next, $this->allowedNext(), true);
    }

    public function label(): string
    {
        return match ($this) {
            self::Pending => 'Menunggu persetujuan',
            self::Approved => 'Siap diambil',
            self::Rejected => 'Ditolak',
            self::Borrowed => 'Dipinjam',
            self::Overdue => 'Terlambat',
            self::ReturnRequested => 'Menunggu pengembalian',
            self::Returned => 'Dikembalikan',
            self::Cancelled => 'Dibatalkan',
        };
    }

    /** @return list<string> */
    public static function values(array $cases): array
    {
        return array_map(fn (self $c) => $c->value, $cases);
    }
}
