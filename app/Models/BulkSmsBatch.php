<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BulkSmsBatch extends Model
{
    protected $fillable = [
        'user_id',
        'audience',
        'sms_template_id',
        'template_name',
        'message',
        'recipient_count',
        'sent_count',
        'failed_count',
        'skipped_count',
        'user_type_id',
    ];

    public function sender(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function template(): BelongsTo
    {
        return $this->belongsTo(SmsTemplate::class, 'sms_template_id');
    }

    public function recipients(): HasMany
    {
        return $this->hasMany(BulkSmsRecipient::class);
    }

    public function userType(): BelongsTo
    {
        return $this->belongsTo(UserType::class);
    }

    public function toApiArray(): array
    {
        return [
            'id' => $this->id,
            'audience' => $this->audience,
            'template_name' => $this->template_name,
            'message' => $this->message,
            'recipient_count' => (int) $this->recipient_count,
            'sent_count' => (int) $this->sent_count,
            'failed_count' => (int) $this->failed_count,
            'skipped_count' => (int) $this->skipped_count,
            'user_type_id' => $this->user_type_id,
            'created_at' => optional($this->created_at)?->toIso8601String(),
            'recipients' => $this->relationLoaded('recipients')
                ? $this->recipients->map(fn (BulkSmsRecipient $row) => $row->toApiArray())->values()->all()
                : null,
        ];
    }
}
