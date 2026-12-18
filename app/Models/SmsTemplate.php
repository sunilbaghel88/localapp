<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SmsTemplate extends Model
{
    public const AUDIENCE_CUSTOMER = 'customer';

    public const AUDIENCE_PARTNER = 'partner';

    public const AUDIENCE_BOTH = 'both';

    protected $fillable = [
        'name',
        'audience',
        'body',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
        ];
    }

    public function batches(): HasMany
    {
        return $this->hasMany(BulkSmsBatch::class);
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }

    public function scopeForAudience(Builder $query, string $audience): Builder
    {
        return $query->where(function (Builder $builder) use ($audience) {
            $builder->where('audience', self::AUDIENCE_BOTH)
                ->orWhere('audience', $audience);
        });
    }
}
