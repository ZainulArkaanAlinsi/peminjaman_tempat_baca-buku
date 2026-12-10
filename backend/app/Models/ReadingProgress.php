<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ReadingProgress extends Model
{
    protected $table = 'reading_progress';

    protected $fillable = ['user_id', 'book_id', 'chapter_position', 'percent'];

    public function book(): BelongsTo
    {
        return $this->belongsTo(Book::class);
    }
}
