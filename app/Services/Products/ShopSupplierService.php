<?php

namespace App\Services\Products;

use App\Models\Shop;
use App\Models\ShopSupplier;
use Illuminate\Support\Str;

class ShopSupplierService
{
    public function find(Shop $shop, ?string $name = null, ?string $gstin = null): ?ShopSupplier
    {
        $gstin = $this->normalizeGstin($gstin);
        $name = trim((string) $name);

        if ($gstin !== null) {
            $match = ShopSupplier::query()
                ->where('shop_id', $shop->id)
                ->whereRaw('UPPER(gstin) = ?', [$gstin])
                ->first();
            if ($match) {
                return $match;
            }
        }

        if ($name !== '') {
            return ShopSupplier::query()
                ->where('shop_id', $shop->id)
                ->whereRaw('LOWER(name) = ?', [mb_strtolower($name)])
                ->first();
        }

        return null;
    }

    public function resolve(
        Shop $shop,
        ?string $name = null,
        ?string $gstin = null,
        ?float $margin = null,
        bool $updateMargin = false,
    ): ?ShopSupplier {
        $gstin = $this->normalizeGstin($gstin);
        $name = trim((string) $name);
        if ($gstin === null && $name === '') {
            return null;
        }

        $supplier = $this->find($shop, $name !== '' ? $name : null, $gstin);
        if (! $supplier) {
            return ShopSupplier::create([
                'shop_id' => $shop->id,
                'name' => $name !== '' ? Str::limit($name, 255, '') : ($gstin ?? 'Supplier'),
                'gstin' => $gstin,
                'default_margin_percent' => max(0, (float) ($margin ?? 0)),
            ]);
        }

        $dirty = false;
        if ($name !== '' && $supplier->name !== $name) {
            $supplier->name = Str::limit($name, 255, '');
            $dirty = true;
        }
        if ($gstin !== null && $supplier->gstin !== $gstin) {
            $supplier->gstin = $gstin;
            $dirty = true;
        }
        if ($updateMargin && $margin !== null) {
            $supplier->default_margin_percent = max(0, $margin);
            $dirty = true;
        }
        if ($dirty) {
            $supplier->save();
        }

        return $supplier;
    }

    public function applyMarginToProducts(ShopSupplier $supplier, float $margin): array
    {
        $margin = max(0, $margin);
        $supplier->default_margin_percent = $margin;
        $supplier->save();

        $productsUpdated = 0;
        $variantsUpdated = 0;
        $supplier->load('products.variants');
        foreach ($supplier->products as $product) {
            $variantsUpdated += ProductMargin::applyToProduct($product, $margin);
            $productsUpdated++;
        }

        return [
            'products_updated' => $productsUpdated,
            'variants_updated' => $variantsUpdated,
        ];
    }

    public function normalizeGstin(mixed $value): ?string
    {
        $value = strtoupper(preg_replace('/\s+/', '', trim((string) $value)) ?? '');

        return $value === '' ? null : Str::limit($value, 15, '');
    }
}
