<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BulkSmsRecipient extends Model
{
    protected $fillable = [
        'bulk_sms_batch_id',
        'user_id',
        'name',
        'phone',
        'status',
        'error',
        'sent_at',
    ];

    protected function casts(): array
    {
        return [
            'sent_at' => 'datetime',
        ];
    }

    public function batch(): BelongsTo
    {
        return $this->belongsTo(BulkSmsBatch::class, 'bulk_sms_batch_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function toApiArray(): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'name' => $this->name,
            'phone' => $this->phone,
            'status' => $this->status,
            'error' => $this->error,
            'sent_at' => optional($this->sent_at)?->toIso8601String(),
        ];
    }
}
