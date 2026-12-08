<?php

namespace App\Http\Controllers\Api\Shop;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\Shop;
use App\Models\ShopSupplier;
use App\Services\Products\ShopSupplierService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class ShopSupplierController extends Controller
{
    public function index(Request $request, ShopSupplierService $suppliers): JsonResponse
    {
        $this->authorize('viewAny', Product::class);

        $data = $request->validate([
            'shop_id' => ['required', 'integer', Rule::exists('shops', 'id')],
            'q' => ['nullable', 'string', 'max:255'],
            'gstin' => ['nullable', 'string', 'max:15'],
        ]);

        $shop = $this->ownedShop((int) $data['shop_id']);
        $query = ShopSupplier::query()
            ->where('shop_id', $shop->id)
            ->withCount('products')
            ->orderBy('name');

        $gstin = $suppliers->normalizeGstin($data['gstin'] ?? null);
        if ($gstin !== null) {
            $query->whereRaw('UPPER(gstin) = ?', [$gstin]);
        }

        if ($request->filled('q')) {
            $term = '%'.mb_strtolower(trim((string) $request->q)).'%';
            $query->where(function ($inner) use ($term) {
                $inner->whereRaw('LOWER(name) like ?', [$term])
                    ->orWhereRaw('LOWER(gstin) like ?', [$term]);
            });
        }

        return response()->json([
            'suppliers' => $query->get(),
        ]);
    }

    public function store(Request $request, ShopSupplierService $suppliers): JsonResponse
    {
        $this->authorize('create', Product::class);

        $data = $request->validate([
            'shop_id' => ['required', 'integer', Rule::exists('shops', 'id')],
            'name' => ['required', 'string', 'max:255'],
            'gstin' => ['nullable', 'string', 'max:15'],
            'default_margin_percent' => ['nullable', 'numeric', 'min:0', 'max:999'],
        ]);

        $shop = $this->ownedShop((int) $data['shop_id']);
        $gstin = $suppliers->normalizeGstin($data['gstin'] ?? null);
        $this->ensureGstinUnique($shop->id, $gstin);

        $supplier = ShopSupplier::create([
            'shop_id' => $shop->id,
            'name' => trim($data['name']),
            'gstin' => $gstin,
            'default_margin_percent' => (float) ($data['default_margin_percent'] ?? 0),
        ]);

        return response()->json([
            'supplier' => $supplier->loadCount('products'),
        ], 201);
    }

    public function show(ShopSupplier $supplier): JsonResponse
    {
        $this->authorize('viewAny', Product::class);
        $this->ownedSupplier($supplier);

        return response()->json([
            'supplier' => $supplier->loadCount('products'),
        ]);
    }

    public function update(Request $request, ShopSupplier $supplier, ShopSupplierService $suppliers): JsonResponse
    {
        $this->authorize('updateAny', Product::class);
        $this->ownedSupplier($supplier);

        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'gstin' => ['nullable', 'string', 'max:15'],
            'default_margin_percent' => ['nullable', 'numeric', 'min:0', 'max:999'],
        ]);

        if (array_key_exists('gstin', $data)) {
            $gstin = $suppliers->normalizeGstin($data['gstin']);
            $this->ensureGstinUnique($supplier->shop_id, $gstin, $supplier->id);
            $supplier->gstin = $gstin;
        }
        if (array_key_exists('name', $data)) {
            $supplier->name = trim((string) $data['name']);
        }
        if (array_key_exists('default_margin_percent', $data)) {
            $supplier->default_margin_percent = (float) $data['default_margin_percent'];
        }
        $supplier->save();

        return response()->json([
            'supplier' => $supplier->loadCount('products'),
        ]);
    }

    public function applyMargin(Request $request, ShopSupplier $supplier, ShopSupplierService $suppliers): JsonResponse
    {
        $this->authorize('updateAny', Product::class);
        $this->ownedSupplier($supplier);

        $data = $request->validate([
            'default_margin_percent' => ['required', 'numeric', 'min:0', 'max:999'],
        ]);

        $result = $suppliers->applyMarginToProducts(
            $supplier,
            (float) $data['default_margin_percent'],
        );

        return response()->json([
            'supplier' => $supplier->fresh()->loadCount('products'),
            'products_updated' => $result['products_updated'],
            'variants_updated' => $result['variants_updated'],
        ]);
    }

    protected function ownedShop(int $shopId): Shop
    {
        return Shop::query()
            ->where('user_id', Auth::id())
            ->where('id', $shopId)
            ->firstOrFail();
    }

    protected function ownedSupplier(ShopSupplier $supplier): void
    {
        $supplier->loadMissing('shop');
        if (! $supplier->shop || $supplier->shop->user_id !== Auth::id()) {
            abort(403);
        }
    }

    protected function ensureGstinUnique(int $shopId, ?string $gstin, ?int $ignoreId = null): void
    {
        if ($gstin === null) {
            return;
        }

        $exists = ShopSupplier::query()
            ->where('shop_id', $shopId)
            ->whereRaw('UPPER(gstin) = ?', [$gstin])
            ->when($ignoreId, fn ($q) => $q->where('id', '!=', $ignoreId))
            ->exists();

        if ($exists) {
            throw ValidationException::withMessages([
                'gstin' => __('A supplier with this GSTIN already exists for this shop.'),
            ]);
        }
    }
}
