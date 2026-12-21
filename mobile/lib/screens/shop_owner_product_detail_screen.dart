import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../models/product.dart';
import '../models/product_image.dart';
import '../models/product_variant.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../l10n/l10n.dart';

class ShopOwnerProductDetailScreen extends StatefulWidget {
  final int productId;

  const ShopOwnerProductDetailScreen({super.key, required this.productId});

  @override
  State<ShopOwnerProductDetailScreen> createState() =>
      _ShopOwnerProductDetailScreenState();
}

class _ShopOwnerProductDetailScreenState
    extends State<ShopOwnerProductDetailScreen> {
  final ApiService _api = ApiService();
  Product? _product;
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _api.getShopProduct(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = p;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: product == null ? null : 72,
        title: product == null
            ? Text(context.l10n.product)
            : ProductNameText(
                product.name,
                hindi: product.nameHi,
                maxLines: 1,
                hindiMaxLines: 1,
              ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/owner/products');
            }
          },
        ),
        actions: [
          if (product != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push('/owner/products/${product.id}/edit'),
            ),
        ],
      ),
      body: _loading && product == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && product == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _load,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            )
          : product == null
          ? Center(child: Text(context.l10n.notFound))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.status.toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 12),
                        if (product.shop != null)
                          Text(
                            context.l10n.shopColon(
                              product.shop!.name.toString(),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        if (product.category != null)
                          Text(
                            context.l10n.categoryColon(product.category!.name),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        if ((product.brand ?? '').trim().isNotEmpty)
                          Text(
                            context.l10n.brandColon(
                              (product.brand ?? '').trim().toString(),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        if ((product.hsnCode ?? '').trim().isNotEmpty)
                          Text(
                            context.l10n.hsnColon(product.hsnCode.toString()),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        if (product.supplier != null)
                          Text(
                            context.l10n.supplierColon(
                              product.supplier!.name.toString(),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        Text(
                          context.l10n.marginColon(
                            product.marginPercent ==
                                    product.marginPercent.roundToDouble()
                                ? product.marginPercent.toStringAsFixed(0)
                                : product.marginPercent.toStringAsFixed(2),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          product.priceVisibleOnEshop
                              ? context.l10n.eshopPriceVisible
                              : context.l10n.eshopPriceHidden,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.slugColon(product.slug.toString()),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                if (product.description != null &&
                    product.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.description,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(product.description!),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  context.l10n.variants,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (product.variants.isEmpty)
                  Text(context.l10n.noVariantsYet)
                else
                  ...product.variants.map((v) => _VariantCard(variant: v)),
                const SizedBox(height: 16),
                Text(
                  context.l10n.images,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (product.images.isEmpty)
                  Text(context.l10n.noImagesYet)
                else
                  _ImagesGrid(images: product.images),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push('/owner/products/${product.id}/edit'),
                  label: Text(context.l10n.editProduct),
                ),
              ],
            ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  final ProductVariant variant;

  const _VariantCard({required this.variant});

  @override
  Widget build(BuildContext context) {
    final attrs = variant.attributes ?? const {};
    final attrText = attrs.isEmpty
        ? '—'
        : attrs.entries.map((e) => '${e.key}: ${e.value}').join(', ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  variant.name?.trim().isNotEmpty == true
                      ? variant.name!
                      : variant.sku ?? context.l10n.variant,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  variant.isActive
                      ? context.l10n.active
                      : context.l10n.inactive,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            if ((variant.goodsDescription ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                variant.goodsDescription!.trim(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              context.l10n.skuColon((variant.sku ?? '—').toString()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              context.l10n.priceColon(variant.price.toStringAsFixed(2)),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (variant.costPrice != null)
              Text(
                context.l10n.lastPurchaseRateColon(
                  variant.costPrice!.toStringAsFixed(2),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (variant.compareAtPrice != null)
              Text(
                context.l10n.compareAtColon(
                  variant.compareAtPrice!.toStringAsFixed(2),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Text(
              context.l10n.stockColon(variant.stock.toString()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.attributesColon(attrText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagesGrid extends StatelessWidget {
  final List<ProductImage> images;

  const _ImagesGrid({required this.images});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, i) {
        final img = images[i];
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: img.fullUrl,
                height: 90,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 90,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 90,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
            if (img.isPrimary)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.l10n.primary,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
