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
            $this->loadMissing('offlineBill');

            return $this->offlineBill?->displayLabel() ?: 'Order #OB'.$this->offline_bill_id;
        }

        return '—';
    }

    public function shopName(): ?string
    {
        return $this->order?->shop?->name ?? $this->offlineBill?->shop?->name;
    }

    public function customerUser(): ?User
    {
        return $this->order?->user ?? $this->offlineBill?->customer;
    }

    public function customerName(): ?string
    {
        $name = trim((string) ($this->customerUser()?->name ?? ''));

        return $name === '' ? null : $name;
    }

    /**
     * @return array{id:int, name:string}|null
     */
    protected function customerPayload(): ?array
    {
        $customer = $this->customerUser();
        if (! $customer) {
            return null;
        }

        $name = trim((string) $customer->name);

        return [
            'id' => $customer->id,
            'name' => $name === '' ? 'Customer' : $name,
        ];
    }

    /**
     * Partner-facing grant payload. List views omit line items.
     *
     * @return array<string, mixed>
     */
    public function toPartnerArray(bool $includeItems = false): array
    {
        $shop = $this->order?->shop ?? $this->offlineBill?->shop;
        $customer = $this->customerPayload();
        $itemsCount = $this->order
            ? (int) ($this->order->items_count ?? ($this->relationLoaded('order') && $this->order->relationLoaded('items')
                ? $this->order->items->count()
                : 0))
            : 0;

        $orderPayload = null;
        if ($this->order) {
            $orderPayload = [
                'id' => $this->order->id,
                'shop_id' => $this->order->shop_id,
                'address_id' => $this->order->address_id,
                'items_count' => $itemsCount,
                'shop' => $this->order->shop
                    ? [
                        'id' => $this->order->shop->id,
                        'name' => $this->order->shop->name,
                    ]
                    : null,
                'customer' => $customer,
            ];
            if ($includeItems) {
                $orderPayload['items'] = $this->order->items
                    ->map(fn (OrderItem $item) => $this->partnerOrderItem($item))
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
            'customer' => $customer,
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
                    'bill_number' => $this->offlineBill->orderNumber(),
                    'order_number' => $this->offlineBill->orderNumber(),
                    'shop' => $this->offlineBill->shop
                        ? [
                            'id' => $this->offlineBill->shop->id,
                            'name' => $this->offlineBill->shop->name,
                        ]
                        : null,
                    'customer' => $customer,
                ]
                : null,
        ];
    }

    /**
     * @return array<string, mixed>
     */
    protected function partnerOrderItem(OrderItem $item): array
    {
        $product = $item->product;
        $variants = collect();
        if ($product && $product->relationLoaded('variants')) {
            $variants = $product->variants;
        }
        if ($item->relationLoaded('variant') && $item->variant && ! $variants->contains('id', $item->variant->id)) {
            $variants = $variants->push($item->variant);
        }

        $mappedVariants = $variants
            ->unique('id')
            ->values()
            ->map(fn ($variant) => [
                'id' => $variant->id,
                'label' => $variant->name ?: $variant->sku ?: '#'.$variant->id,
                'price' => (float) $variant->price,
                'stock' => (int) $variant->stock,
            ]);

        return [
            'name' => $item->name,
            'name_hi' => is_string($item->name_hi) ? $item->name_hi : null,
            'quantity' => (int) $item->quantity,
            'product_id' => $item->product_id,
            'product_variant_id' => $item->product_variant_id,
            'brand' => $product?->brand?->name,
            'variants' => $mappedVariants->all(),
        ];
    }
}
