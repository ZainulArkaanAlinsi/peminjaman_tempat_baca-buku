<?php

namespace App\Http\Resources;

use App\Enums\LoanStatus;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Loan */
class LoanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'book' => new BookResource($this->whenLoaded('book')),
            'member' => $this->when(
                $request->user()?->isAdmin() && $this->relationLoaded('user'),
                fn () => ['id' => $this->user->id, 'name' => $this->user->name, 'email' => $this->user->email],
            ),
            'copy_code' => $this->whenLoaded('copy', fn () => $this->copy?->code),
            'requested_at' => $this->requested_at?->toIso8601String(),
            'approved_at' => $this->approved_at?->toIso8601String(),
            'borrowed_at' => $this->borrowed_at?->toIso8601String(),
            'due_at' => $this->due_at?->toIso8601String(),
            'return_requested_at' => $this->return_requested_at?->toIso8601String(),
            'returned_at' => $this->returned_at?->toIso8601String(),
            'cancelled_at' => $this->cancelled_at?->toIso8601String(),
            'is_late' => $this->isLate(),
            'rejection_reason' => $this->rejection_reason,
            'member_note' => $this->member_note,
            'can_cancel' => $this->status->canTransitionTo(LoanStatus::Cancelled),
            'can_request_return' => $this->status->canTransitionTo(LoanStatus::ReturnRequested),
        ];
    }
}
