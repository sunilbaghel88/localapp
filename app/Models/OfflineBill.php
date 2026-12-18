<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class OfflineBill extends Model
{
    protected $fillable = [
        'shop_id',
        'created_by',
        'type',
        'bill_number',
        'payment_mode',
        'customer_id',
        'partner_id',
        'reward_points',
        'amount',
        'remarks',
        'image_path',
    ];

    protected $casts = [
        'reward_points' => 'integer',
        'amount' => 'decimal:2',
    ];

    protected $appends = [
        'image_url',
    ];

    public function shop(): BelongsTo
    {
        return $this->belongsTo(Shop::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function partner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'partner_id');
    }

    public function rewardGrants(): HasMany
    {
        return $this->hasMany(UserRewardGrant::class);
    }

    public static function formatDebitOrderNumber(int $shopId, int $sequence): string
    {
        return sprintf('S%d-%04d', $shopId, $sequence);
    }

    public static function nextDebitBillNumber(int $shopId): string
    {
        $last = static::query()
            ->where('shop_id', $shopId)
            ->where('type', 'debit')
            ->whereNotNull('bill_number')
            ->orderByDesc('id')
            ->value('bill_number');

        $seq = 1;
        if (is_string($last) && preg_match('/(\d+)\s*$/', $last, $matches) === 1) {
            $seq = ((int) $matches[1]) + 1;
        }

        return static::formatDebitOrderNumber($shopId, $seq);
    }

    public function orderNumber(): ?string
    {
        if (! filled($this->bill_number)) {
            return null;
        }

        return (string) $this->bill_number;
    }

    public function displayLabel(): string
    {
        $number = $this->orderNumber();
        if ($number !== null) {
            return 'Order #'.$number;
        }

        return $this->type === 'debit'
            ? 'Order #'.static::formatDebitOrderNumber((int) $this->shop_id, (int) $this->id)
            : 'Offline bill #'.$this->id;
    }

    public function getImageUrlAttribute(): ?string
    {
        if (blank($this->image_path)) {
            return null;
        }

        $path = ltrim((string) $this->image_path, '/');
        if (str_starts_with($path, 'storage/')) {
            $path = substr($path, strlen('storage/'));
        }

        return secure_url('media/'.$path);
    }
}
