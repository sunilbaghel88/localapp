<?php

namespace App\Http\Controllers\Api\Shop;

use App\Http\Controllers\Controller;
use App\Services\Products\ProductHindiNameService;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\ProductImage;
use App\Models\ProductVariant;
use App\Models\Shop;
use App\Models\ShopSupplier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class ShopProductController extends Controller
{
    protected function authorizeForShopOwnerProduct(string $ability, ?Product $product = null): void
    {
        // Let Filament/Shield-style permissions drive access.
        // ProductPolicy will enforce permission checks; we still validate ownership below.
        if ($product) {
            $this->authorize($ability, $product);
            return;
        }
        $this->authorize($ability, Product::class);
    }

    protected function ensureProductBelongsToCurrentUser(Product $product): void
    {
        if (! $product->relationLoaded('shop')) {
            $product->load('shop');
        }

        if (! $product->shop || $product->shop->user_id !== Auth::id()) {
            abort(403);
        }
    }

    protected function uniqueSlug(?int $ignoreProductId, string $baseSlug): string
    {
        $slug = $baseSlug;
        $counter = 2;

        while (Product::query()
            ->when($ignoreProductId, fn ($q) => $q->where('id', '!=', $ignoreProductId))
            ->where('slug', $slug)
            ->exists()) {
            $slug = $baseSlug . '-' . $counter;
            $counter++;
        }

        return $slug;
    }

    public function index(Request $request): JsonResponse
    {
        $this->authorizeForShopOwnerProduct('viewAny');

        $query = Product::query()
            ->whereHas('shop', fn ($q) => $q->where('user_id', Auth::id()));

        if ($request->filled('search')) {
            $term = '%'.mb_strtolower(trim((string) $request->search)).'%';
            $query->where(function ($q) use ($term) {
                $q->whereRaw('LOWER(products.name) like ?', [$term])
                    ->orWhereRaw('LOWER(products.name_hi) like ?', [$term])
                    ->orWhereRaw('LOWER(products.description) like ?', [$term])
                    ->orWhereRaw('LOWER(products.hsn_code) like ?', [$term])
                    ->orWhereHas('brand', fn ($brand) => $brand->whereRaw('LOWER(name) like ?', [$term]))
                    ->orWhereHas('supplier', fn ($supplier) => $supplier->whereRaw('LOWER(name) like ?', [$term]))
                    ->orWhereHas('variants', function ($variant) use ($term) {
                        $variant->whereRaw('LOWER(name) like ?', [$term])
                            ->orWhereRaw('LOWER(sku) like ?', [$term])
                            ->orWhereRaw('LOWER(item_code) like ?', [$term])
                            ->orWhereRaw('LOWER(goods_description) like ?', [$term]);
                    });
            });
        }

        if ($request->filled('subcategory_id')) {
            $query->where('category_id', (int) $request->subcategory_id);
        } elseif ($request->filled('category_id')) {
            $categoryId = (int) $request->category_id;
            $childIds = Category::query()
                ->where('is_active', true)
                ->where('parent_id', $categoryId)
                ->pluck('id');
            $query->whereIn('category_id', $childIds->push($categoryId));
        } elseif ($request->filled('category') && $request->category !== 'featured') {
            $categorySlug = (string) $request->category;

            $category = Category::query()
                ->where('slug', $categorySlug)
                ->where('is_active', true)
                ->first();

            if ($category) {
                if ($category->parent_id === null) {
                    $childIds = Category::query()
                        ->where('is_active', true)
                        ->where('parent_id', $category->id)
                        ->pluck('id');

                    $query->whereIn('category_id', $childIds->push($category->id));
                } else {
                    $query->where('category_id', $category->id);
                }
            }
        }

        if ($request->filled('brand_id')) {
            $query->where('brand_id', (int) $request->brand_id);
        }

        $stockSum = '(select coalesce(sum(pv.stock), 0) from product_variants pv where pv.product_id = products.id)';
        $stockFilter = (string) $request->get('stock', '');
        if ($stockFilter === 'in') {
            $query->whereRaw($stockSum.' > 0');
        } elseif ($stockFilter === 'out') {
            $query->whereRaw($stockSum.' <= 0');
        } elseif ($stockFilter === 'low') {
            $query->whereRaw($stockSum.' > 0')->whereRaw($stockSum.' <= 10');
        }

        if ($request->boolean('recent')) {
            $query->where('products.created_at', '>=', now()->subDays(14));
        }

        if ($request->filled('status')) {
            $query->where('status', (string) $request->status);
        }

        $sort = $request->get('sort', 'latest');
        switch ($sort) {
            case 'price_low':
            case 'sell_low':
                $query->orderByRaw(
                    '(select min(pv.price) from product_variants pv where pv.product_id = products.id and pv.is_active = true) asc nulls last'
                );
                break;
            case 'price_high':
            case 'sell_high':
                $query->orderByRaw(
                    '(select max(pv.price) from product_variants pv where pv.product_id = products.id and pv.is_active = true) desc nulls last'
                );
                break;
            case 'purchase_low':
                $query->orderByRaw(
                    '(select min(pv.cost_price) from product_variants pv where pv.product_id = products.id) asc nulls last'
                );
                break;
            case 'purchase_high':
                $query->orderByRaw(
                    '(select max(pv.cost_price) from product_variants pv where pv.product_id = products.id) desc nulls last'
                );
                break;
            case 'stock':
                $query->orderByRaw($stockSum.' desc');
                break;
            case 'brand':
                $query->orderByRaw('(select name from brands where brands.id = products.brand_id) asc nulls last');
                break;
            case 'category':
                $query->orderByRaw('(select name from categories where categories.id = products.category_id) asc nulls last');
                break;
            case 'name':
                $query->orderBy('name', 'asc');
                break;
            default:
                $query->latest();
        }

        $perPage = min((int) $request->get('per_page', 12), 50);

        $products = $query->with([
            'images' => function ($q) {
                $q->where('is_primary', true)->orWhereNull('is_primary')->orderBy('sort_order')->limit(1);
            },
            'variants' => function ($q) {
                $q->orderBy('id');
            },
            'category.parent',
            'shop',
            'brand',
            'supplier',
        ])->paginate($perPage)->withQueryString();

        return response()->json([
            'products' => $products,
        ]);
    }

    public function show(Product $product): JsonResponse
    {
        $this->ensureProductBelongsToCurrentUser($product);
        $this->authorizeForShopOwnerProduct('view', $product);

        $product->load([
            'shop',
            'category',
            'brand',
            'supplier',
            'images' => fn ($q) => $q->orderByDesc('is_primary')->orderBy('sort_order'),
            'variants' => fn ($q) => $q->orderBy('id'),
        ]);

        return response()->json([
            'product' => $product,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $user = Auth::user();
        $this->authorizeForShopOwnerProduct('create');

        $data = $request->validate([
            'shop_id' => ['required', Rule::exists('shops', 'id')],
            'name' => ['required', 'string', 'max:255'],
            'name_hi' => ['nullable', 'string', 'max:255'],
            'slug' => ['nullable', 'string', 'max:255'],
            'status' => ['required', Rule::in(['draft', 'published', 'archived'])],
            'category_id' => ['required', Rule::exists('categories', 'id')],
            'brand_id' => ['nullable', Rule::exists('brands', 'id')],
            'brand_name' => ['nullable', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'hsn_code' => ['nullable', 'string', 'max:16'],
            'supplier_id' => ['nullable', 'integer'],
            'margin_percent' => ['nullable', 'numeric', 'min:0', 'max:999'],
            'price_visible_on_eshop' => ['sometimes', 'boolean'],
            'variants' => ['required', 'array', 'min:1'],
            'variants.*.sku' => ['required', 'string', 'max:255'],
            'variants.*.name' => ['nullable', 'string', 'max:255'],
            'variants.*.item_code' => ['nullable', 'string', 'max:64'],
            'variants.*.price' => ['required', 'numeric', 'min:0'],
            'variants.*.cost_price' => ['nullable', 'numeric', 'min:0'],
            'variants.*.compare_at_price' => ['nullable', 'numeric', 'min:0'],
            'variants.*.stock' => ['required', 'integer', 'min:0'],
            'variants.*.is_active' => ['required', 'boolean'],
            'variants.*.attributes' => ['nullable', 'array'],
            'images' => ['nullable', 'array'],
            'images.*.url' => ['required_with:images', 'string', 'max:2048'],
            'images.*.is_primary' => ['nullable', 'boolean'],
            'images.*.sort_order' => ['nullable', 'integer', 'min:0'],
        ]);

        $shop = Shop::query()
            ->where('user_id', $user->id)
            ->where('id', (int) $data['shop_id'])
            ->firstOrFail();

        $supplierId = $this->ownedSupplierId($shop->id, $data['supplier_id'] ?? null);

        $brandId = $data['brand_id'] ?? null;
        if (empty($brandId) && ! empty($data['brand_name'])) {
            $brand = Brand::create([
                'name' => $data['brand_name'],
                'slug' => Str::slug($data['brand_name']),
                'is_approved' => true,
                'created_by' => $user->id,
            ]);
            $brandId = $brand->getKey();
        }

        $baseSlug = ! empty($data['slug']) ? (string) $data['slug'] : Str::slug((string) $data['name']);
        $slug = $this->uniqueSlug(null, $baseSlug);

        $product = Product::create([
            'shop_id' => $shop->id,
            'category_id' => (int) $data['category_id'],
            'brand_id' => $brandId,
            'supplier_id' => $supplierId,
            'name' => $data['name'],
            'name_hi' => $this->nullableNameHi($data['name_hi'] ?? null),
            'slug' => $slug,
            'description' => $data['description'] ?? null,
            'status' => $data['status'],
            'hsn_code' => $data['hsn_code'] ?? null,
            'margin_percent' => (float) ($data['margin_percent'] ?? 0),
            'price_visible_on_eshop' => (bool) ($data['price_visible_on_eshop'] ?? false),
        ]);

        foreach ($data['variants'] as $variant) {
            ProductVariant::create([
                'product_id' => $product->id,
                'sku' => $variant['sku'] ?? null,
                'name' => $variant['name'] ?? null,
                'item_code' => $this->nullableItemCode($variant['item_code'] ?? null),
                'stock' => (int) ($variant['stock'] ?? 0),
                'price' => (float) ($variant['price'] ?? 0),
                'cost_price' => array_key_exists('cost_price', $variant) ? ($variant['cost_price'] === null ? null : (float) $variant['cost_price']) : null,
                'compare_at_price' => array_key_exists('compare_at_price', $variant) ? ($variant['compare_at_price'] === null ? null : (float) $variant['compare_at_price']) : null,
                'attributes' => $variant['attributes'] ?? [],
                'is_active' => (bool) ($variant['is_active'] ?? true),
            ]);
        }

        $images = $data['images'] ?? [];
        foreach ($images as $image) {
            ProductImage::create([
                'product_id' => $product->id,
                'url' => $image['url'],
                'product_variant_id' => null,
                'is_primary' => (bool) ($image['is_primary'] ?? false),
                'sort_order' => (int) ($image['sort_order'] ?? 0),
            ]);
        }

        $product->load([
            'shop',
            'category',
            'brand',
            'supplier',
            'images' => fn ($q) => $q->orderByDesc('is_primary')->orderBy('sort_order'),
            'variants' => fn ($q) => $q->orderBy('id'),
        ]);

        return response()->json([
            'product' => $product,
        ], 201);
    }

    public function update(Request $request, Product $product): JsonResponse
    {
        $user = Auth::user();

        $imagesWasProvided = $request->has('images');

        $this->ensureProductBelongsToCurrentUser($product);
        $this->authorizeForShopOwnerProduct('update', $product);

        $data = $request->validate([
            'shop_id' => ['required', Rule::exists('shops', 'id')],
            'name' => ['required', 'string', 'max:255'],
            'name_hi' => ['nullable', 'string', 'max:255'],
            'slug' => ['nullable', 'string', 'max:255', Rule::unique('products', 'slug')->ignore($product->id)],
            'status' => ['required', Rule::in(['draft', 'published', 'archived'])],
            'category_id' => ['required', Rule::exists('categories', 'id')],
            'brand_id' => ['nullable', Rule::exists('brands', 'id')],
            'brand_name' => ['nullable', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'hsn_code' => ['nullable', 'string', 'max:16'],
            'supplier_id' => ['nullable', 'integer'],
            'margin_percent' => ['nullable', 'numeric', 'min:0', 'max:999'],
            'price_visible_on_eshop' => ['sometimes', 'boolean'],
            'variants' => ['required', 'array', 'min:1'],
            'variants.*.id' => ['nullable', 'integer'],
            'variants.*.sku' => ['required', 'string', 'max:255'],
            'variants.*.name' => ['nullable', 'string', 'max:255'],
            'variants.*.item_code' => ['nullable', 'string', 'max:64'],
            'variants.*.price' => ['required', 'numeric', 'min:0'],
            'variants.*.cost_price' => ['nullable', 'numeric', 'min:0'],
            'variants.*.compare_at_price' => ['nullable', 'numeric', 'min:0'],
            'variants.*.stock' => ['required', 'integer', 'min:0'],
            'variants.*.is_active' => ['required', 'boolean'],
            'variants.*.attributes' => ['nullable', 'array'],
            'images' => ['nullable', 'array'],
            'images.*.id' => ['nullable', 'integer'],
            'images.*.url' => ['required_with:images', 'string', 'max:2048'],
            'images.*.is_primary' => ['nullable', 'boolean'],
            'images.*.sort_order' => ['nullable', 'integer', 'min:0'],
        ]);

        $shop = Shop::query()
            ->where('user_id', $user->id)
            ->where('id', (int) $data['shop_id'])
            ->firstOrFail();

        $supplierId = array_key_exists('supplier_id', $data)
            ? $this->ownedSupplierId($shop->id, $data['supplier_id'] ?? null)
            : $product->supplier_id;

        $brandId = $data['brand_id'] ?? null;
        if (empty($brandId) && ! empty($data['brand_name'])) {
            $brand = Brand::query()->where('name', $data['brand_name'])->first();
            if (! $brand) {
                $brand = Brand::create([
                    'name' => $data['brand_name'],
                    'slug' => Str::slug($data['brand_name']),
                    'is_approved' => true,
                    'created_by' => $user->id,
                ]);
            }
            $brandId = $brand->getKey();
        }

        $baseSlug = ! empty($data['slug']) ? (string) $data['slug'] : Str::slug((string) $data['name']);
        $slug = $this->uniqueSlug($product->id, $baseSlug);

        $product->update([
            'shop_id' => $shop->id,
            'category_id' => (int) $data['category_id'],
            'brand_id' => $brandId,
            'supplier_id' => $supplierId,
            'name' => $data['name'],
            'name_hi' => $this->nullableNameHi($data['name_hi'] ?? null),
            'slug' => $slug,
            'description' => $data['description'] ?? null,
            'status' => $data['status'],
            'hsn_code' => $data['hsn_code'] ?? null,
            'margin_percent' => array_key_exists('margin_percent', $data)
                ? (float) ($data['margin_percent'] ?? 0)
                : $product->margin_percent,
            'price_visible_on_eshop' => (bool) ($data['price_visible_on_eshop'] ?? false),
        ]);

        // Variants: update existing by id, create new, and deactivate removed ones (avoid breaking order history).
        $incomingVariants = $data['variants'] ?? [];
        $incomingVariantIds = collect($incomingVariants)
            ->map(fn ($v) => $v['id'] ?? null)
            ->filter()
            ->values()
            ->all();

        $existingVariants = ProductVariant::query()
            ->where('product_id', $product->id)
            ->get();

        foreach ($existingVariants as $existing) {
            if (! in_array($existing->id, $incomingVariantIds, true)) {
                $existing->update(['is_active' => false]);
            }
        }

        foreach ($incomingVariants as $variant) {
            $variantId = $variant['id'] ?? null;
            if (! empty($variantId)) {
                $existing = ProductVariant::query()
                    ->where('product_id', $product->id)
                    ->where('id', (int) $variantId)
                    ->firstOrFail();

                $existing->update([
                    'sku' => $variant['sku'] ?? null,
                    'name' => $variant['name'] ?? null,
                    'item_code' => $this->nullableItemCode($variant['item_code'] ?? null),
                    'stock' => (int) ($variant['stock'] ?? 0),
                    'price' => (float) ($variant['price'] ?? 0),
                    'cost_price' => array_key_exists('cost_price', $variant) ? ($variant['cost_price'] === null ? null : (float) $variant['cost_price']) : $existing->cost_price,
                    'compare_at_price' => array_key_exists('compare_at_price', $variant) ? ($variant['compare_at_price'] === null ? null : (float) $variant['compare_at_price']) : null,
                    'attributes' => $variant['attributes'] ?? [],
                    'is_active' => (bool) ($variant['is_active'] ?? true),
                ]);
            } else {
                ProductVariant::create([
                    'product_id' => $product->id,
                    'sku' => $variant['sku'] ?? null,
                    'name' => $variant['name'] ?? null,
                    'item_code' => $this->nullableItemCode($variant['item_code'] ?? null),
                    'stock' => (int) ($variant['stock'] ?? 0),
                    'price' => (float) ($variant['price'] ?? 0),
                    'cost_price' => array_key_exists('cost_price', $variant) ? ($variant['cost_price'] === null ? null : (float) $variant['cost_price']) : null,
                    'compare_at_price' => array_key_exists('compare_at_price', $variant) ? ($variant['compare_at_price'] === null ? null : (float) $variant['compare_at_price']) : null,
                    'attributes' => $variant['attributes'] ?? [],
                    'is_active' => (bool) ($variant['is_active'] ?? true),
                ]);
            }
        }

        // Images: update/create by id, and delete removed ones.
        $incomingImages = $data['images'] ?? [];
        $keptImageIds = [];
        foreach ($incomingImages as $image) {
            $imageId = $image['id'] ?? null;
            if (! empty($imageId)) {
                $existing = ProductImage::query()
                    ->where('product_id', $product->id)
                    ->where('id', (int) $imageId)
                    ->firstOrFail();

                $existing->update([
                    'url' => $image['url'],
                    'is_primary' => (bool) ($image['is_primary'] ?? false),
                    'sort_order' => (int) ($image['sort_order'] ?? 0),
                ]);
                $keptImageIds[] = $existing->id;
            } else {
                $created = ProductImage::create([
                    'product_id' => $product->id,
                    'product_variant_id' => null,
                    'url' => $image['url'],
                    'is_primary' => (bool) ($image['is_primary'] ?? false),
                    'sort_order' => (int) ($image['sort_order'] ?? 0),
                ]);
                $keptImageIds[] = $created->id;
            }
        }

        if ($imagesWasProvided) {
            $q = ProductImage::query()->where('product_id', $product->id);
            if (count($keptImageIds) > 0) {
                $q->whereNotIn('id', $keptImageIds);
            }
            $q->delete();
        }

        $product->load([
            'shop',
            'category',
            'brand',
            'supplier',
            'images' => fn ($q) => $q->orderByDesc('is_primary')->orderBy('sort_order'),
            'variants' => fn ($q) => $q->orderBy('id'),
        ]);

        return response()->json([
            'product' => $product,
        ]);
    }

    public function hindiName(Request $request, ProductHindiNameService $hindiNames): JsonResponse
    {
        $this->authorizeForShopOwnerProduct('create');

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
        ]);

        $nameHi = $hindiNames->translate($data['name'], $request->user());
        if ($nameHi === null) {
            throw ValidationException::withMessages([
                'name' => __('Could not get a Hindi name. Try again.'),
            ]);
        }

        return response()->json([
            'name_hi' => $nameHi,
        ]);
    }

    protected function nullableNameHi(mixed $value): ?string
    {
        $value = trim((string) ($value ?? ''));

        return $value === '' ? null : $value;
    }

    protected function nullableItemCode(mixed $value): ?string
    {
        $value = trim((string) ($value ?? ''));

        return $value === '' ? null : $value;
    }

    protected function ownedSupplierId(int $shopId, mixed $supplierId): ?int
    {
        if ($supplierId === null || $supplierId === '') {
            return null;
        }

        $id = (int) $supplierId;
        $exists = ShopSupplier::query()
            ->where('shop_id', $shopId)
            ->where('id', $id)
            ->exists();

        if (! $exists) {
            throw ValidationException::withMessages([
                'supplier_id' => __('Select a supplier from this shop.'),
            ]);
        }

        return $id;
    }
}

