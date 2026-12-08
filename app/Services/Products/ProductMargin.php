<?php

namespace App\Services\Products;

use App\Models\Product;

class ProductMargin
{
    public static function sellingFromCost(float $cost, float $margin): float
    {
        if ($cost <= 0) {
            return 0.0;
        }

        $raw = $cost * (1 + $margin / 100);
        $twoDp = round($raw, 2, PHP_ROUND_HALF_UP);

        return (float) round($twoDp, 0, PHP_ROUND_HALF_UP);
    }

    public static function applyToProduct(Product $product, float $margin): int
    {
        $product->margin_percent = $margin;
        $product->save();

        $updated = 0;
        $product->loadMissing('variants');
        foreach ($product->variants as $variant) {
            $cost = (float) ($variant->cost_price ?? 0);
            if ($cost <= 0) {
                continue;
            }
            $variant->price = self::sellingFromCost($cost, $margin);
            $variant->save();
            $updated++;
        }

        return $updated;
    }
}
