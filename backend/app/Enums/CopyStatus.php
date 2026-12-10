<?php

namespace App\Enums;

enum CopyStatus: string
{
    case Available = 'available';
    case OnLoan = 'on_loan';
    case Maintenance = 'maintenance';
    case Lost = 'lost';

    public function label(): string
    {
        return match ($this) {
            self::Available => 'Tersedia',
            self::OnLoan => 'Dipinjam',
            self::Maintenance => 'Perawatan',
            self::Lost => 'Hilang',
        };
    }
}
