<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UserRewardGrant extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'order_id',
        'offline_bill_id',
        'points',
        'granted_by',
        'notes',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    public function offlineBill(): BelongsTo
    {
        return $this->belongsTo(OfflineBill::class);
    }

    public function grantedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'granted_by');
    }

    public function sourceLabel(): string
    {
        if ($this->order_id) {
            return '#'.$this->order_id;
        }

        if ($this->offline_bill_id) {
            return 'Offline bill #'.$this->offline_bill_id;
        }

        return '—';
    }

    public function shopName(): ?string
    {
        return $this->order?->shop?->name ?? $this->offlineBill?->shop?->name;
    }

    public function customerName(): ?string
    {
        $name = trim((string) ($this->order?->user?->name ?? $this->offlineBill?->customer?->name ?? ''));

        return $name === '' ? null : $name;
    }

    /**
     * Partner-facing grant payload. List views omit line items.
     *
     * @return array<string, mixed>
     */
    public function toPartnerArray(bool $includeItems = false): array
    {
        $shop = $this->order?->shop ?? $this->offlineBill?->shop;
        $customerName = $this->customerName();
        $itemsCount = $this->order
            ? (int) ($this->order->items_count ?? ($this->relationLoaded('order') && $this->order->relationLoaded('items')
                ? $this->order->items->count()
                : 0))
            : 0;

        $orderPayload = null;
        if ($this->order) {
            $orderPayload = [
                'id' => $this->order->id,
                'items_count' => $itemsCount,
                'shop' => $this->order->shop
                    ? [
                        'id' => $this->order->shop->id,
                        'name' => $this->order->shop->name,
                    ]
                    : null,
                'customer' => $customerName === null
                    ? null
                    : ['name' => $customerName],
            ];
            if ($includeItems) {
                $orderPayload['items'] = $this->order->items
                    ->map(fn (OrderItem $item) => [
                        'name' => $item->name,
                        'name_hi' => is_string($item->name_hi) ? $item->name_hi : null,
                        'quantity' => (int) $item->quantity,
                    ])
                    ->values()
                    ->all();
            }
        }

        return [
            'id' => $this->id,
            'points' => (int) $this->points,
            'notes' => $this->notes,
            'order_id' => $this->order_id,
            'offline_bill_id' => $this->offline_bill_id,
            'items_count' => $itemsCount,
            'created_at' => $this->created_at,
            'granted_by' => $this->grantedBy
                ? [
                    'id' => $this->grantedBy->id,
                    'name' => $this->grantedBy->name,
                ]
                : null,
            'customer' => $customerName === null
                ? null
                : ['name' => $customerName],
            'shop' => $shop
                ? [
                    'id' => $shop->id,
                    'name' => $shop->name,
                ]
                : null,
            'order' => $orderPayload,
            'offline_bill' => $this->offlineBill
                ? [
                    'id' => $this->offlineBill->id,
                    'shop' => $this->offlineBill->shop
                        ? [
                            'id' => $this->offlineBill->shop->id,
                            'name' => $this->offlineBill->shop->name,
                        ]
                        : null,
                    'customer' => $this->offlineBill->customer
                        ? ['name' => $this->offlineBill->customer->name]
                        : null,
                ]
                : null,
        ];
    }
}
