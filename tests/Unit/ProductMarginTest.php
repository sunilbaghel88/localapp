<?php

use App\Services\Products\ProductMargin;

test('selling price is net rate plus margin rounded half up to the nearest rupee', function () {
    expect(ProductMargin::sellingFromCost(100, 20))->toBe(120.0)
        ->and(ProductMargin::sellingFromCost(125.49, 0))->toBe(125.0)
        ->and(ProductMargin::sellingFromCost(104.5833, 20))->toBe(126.0)
        ->and(ProductMargin::sellingFromCost(0, 20))->toBe(0.0);
});
