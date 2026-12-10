<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Review */
class ReviewResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'rating' => $this->rating,
            'body' => $this->body,
            'author' => $this->whenLoaded('user', fn () => $this->user->name),
            'book' => new BookResource($this->whenLoaded('book')),
            'is_mine' => ($request->user() ?? $request->user('sanctum'))?->id === $this->user_id,
            'is_hidden' => $this->when($request->user()?->isAdmin(), $this->is_hidden),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
