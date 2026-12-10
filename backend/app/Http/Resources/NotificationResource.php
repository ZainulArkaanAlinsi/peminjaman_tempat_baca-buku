<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \Illuminate\Notifications\DatabaseNotification */
class NotificationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'event' => $this->data['event'] ?? null,
            'title' => $this->data['title'] ?? '',
            'body' => $this->data['body'] ?? '',
            'loan_id' => $this->data['loan_id'] ?? null,
            'book_slug' => $this->data['book_slug'] ?? null,
            'read' => $this->read_at !== null,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
