import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/brand.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../l10n/l10n.dart';

const _purchaseBlue = Color(0xFF1565C0);
const _sellGreen = Color(0xFF2E7D32);
const _headerGrey = Color(0xFFF3F4F6);

class ShopOwnerProductSearchScreen extends StatefulWidget {
  const ShopOwnerProductSearchScreen({super.key});

  @override
  State<ShopOwnerProductSearchScreen> createState() =>
      _ShopOwnerProductSearchScreenState();
}

class _ShopOwnerProductSearchScreenState
    extends State<ShopOwnerProductSearchScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final NumberFormat _money = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
  );

  List<Product> _products = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _page = 1;
  int _requestId = 0;
  int _total = 0;

  String _appliedSearch = '';
  int? _categoryId;
  int? _subcategoryId;
  int? _brandId;
  String? _stock;
  bool _recent = false;
  String _sort = 'name';
  bool _showPurchaseRate = false;
  bool _showSellRate = true;
  Timer? _debounce;

  Category? get _selectedCategory {
    for (final c in _categories) {
      if (c.id == _categoryId) return c;
    }
    return null;
  }

  List<Category> get _subcategories => _selectedCategory?.children ?? const [];

  @override
  void initState() {
    super.initState();
    _loadFilters();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFilters() async {
    try {
      final results = await Future.wait([
        _api.getShopCategories(),
        _api.getShopBrands(),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<Category>;
        _brands = results[1] as List<Brand>;
      });
    } catch (_) {
      // Filters stay empty; products can still load.
    }
  }

  Future<void> _load({bool append = false}) async {
    if (!mounted) return;
    if (_loadingMore && append) return;
    if (append && !_hasMore) return;
    if (_loading && append) return;

    final requestId = append ? _requestId : ++_requestId;
    setState(() {
      if (!append) {
        _loading = true;
        _loadingMore = false;
        _error = null;
        _page = 1;
        _products = [];
        _hasMore = true;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final data = await _api.getShopProducts(
        page: _page,
        perPage: 20,
        search: _appliedSearch,
        categoryId: _subcategoryId == null ? _categoryId : null,
        subcategoryId: _subcategoryId,
        brandId: _brandId,
        stock: _stock,
        recent: _recent,
        sort: _sort,
      );
      if (!mounted || requestId != _requestId) return;
      final paginator = data['products'] as Map<String, dynamic>?;
      final list = (paginator?['data'] ?? data['products']) as List<dynamic>?;
      final newItems =
          list
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      setState(() {
        _products = append ? [..._products, ...newItems] : newItems;
        _total = (paginator?['total'] as num?)?.toInt() ?? _products.length;
        _hasMore =
            (paginator?['current_page'] ?? 1) < (paginator?['last_page'] ?? 1);
        _page = append ? _page + 1 : 2;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _appliedSearch = value.trim();
      _load();
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _appliedSearch = '';
    setState(() {});
    _load();
  }

  Future<void> _pickFromList<T>({
    required String title,
    required List<T> items,
    required String Function(T) label,
    required T? selected,
    required void Function(T?) onPicked,
  }) async {
    final picked = await showModalBottomSheet<Object?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            children: [
              ListTile(
                title: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              ListTile(
                title: Text(context.l10n.all),
                trailing: selected == null ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, '__clear__'),
              ),
              ...items.map(
                (item) => ListTile(
                  title: Text(label(item)),
                  trailing: selected == item ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(ctx, item),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    if (picked == '__clear__') {
      onPicked(null);
    } else if (picked is T) {
      onPicked(picked);
    }
  }

  Future<void> _openFilterSheet() async {
    var stock = _stock;
    var recent = _recent;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Widget option(String label, String? value) {
              return ListTile(
                title: Text(label),
                trailing: stock == value ? const Icon(Icons.check) : null,
                onTap: () => setSheet(() => stock = value),
              );
            }

            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(
                      context.l10n.filter,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  option(context.l10n.allStock, null),
                  option(context.l10n.inStock, 'in'),
                  option(context.l10n.lowStock, 'low'),
                  option(context.l10n.outOfStock, 'out'),
                  SwitchListTile(
                    title: Text(context.l10n.recentlyAdded14),
                    value: recent,
                    onChanged: (v) => setSheet(() => recent = v),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            stock = null;
                            recent = false;
                            Navigator.pop(ctx, true);
                          },
                          child: Text(context.l10n.clear),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(context.l10n.apply),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (applied == true && mounted) {
      setState(() {
        _stock = stock;
        _recent = recent;
      });
      _load();
    }
  }

  String get _categoryLabel => _selectedCategory?.name ?? context.l10n.category;
  String get _subcategoryLabel {
    for (final c in _subcategories) {
      if (c.id == _subcategoryId) return c.name;
    }
    return context.l10n.subCategory;
  }

  String get _brandLabel {
    for (final b in _brands) {
      if (b.id == _brandId) return b.name;
    }
    return context.l10n.brand;
  }

  String get _filterLabel {
    if (_recent && _stock != null) return context.l10n.filtered;
    if (_recent) return context.l10n.recent;
    switch (_stock) {
      case 'in':
        return context.l10n.inStock;
      case 'low':
        return context.l10n.lowStock;
      case 'out':
        return context.l10n.outOfStock;
      default:
        return context.l10n.filter;
    }
  }

  String get _sortLabel {
    switch (_sort) {
      case 'brand':
        return context.l10n.brand;
      case 'category':
        return context.l10n.category;
      case 'purchase_high':
        return context.l10n.purchaseHigh;
      case 'purchase_low':
        return context.l10n.purchaseLow;
      case 'sell_high':
        return context.l10n.sellHigh;
      case 'sell_low':
        return context.l10n.sellLow;
      case 'stock':
        return context.l10n.stock;
      case 'latest':
        return context.l10n.newest;
      default:
        return context.l10n.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.productsSearch),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onSubmitted: (v) {
                _debounce?.cancel();
                _appliedSearch = v.trim();
                _load();
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.searchProductsHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _FilterPill(
                  icon: Icons.category_outlined,
                  label: _categoryLabel,
                  selected: _categoryId != null,
                  onTap: () => _pickFromList<Category>(
                    title: context.l10n.category,
                    items: _categories,
                    label: (c) => c.name,
                    selected: _selectedCategory,
                    onPicked: (c) {
                      setState(() {
                        _categoryId = c?.id;
                        _subcategoryId = null;
                      });
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  icon: Icons.account_tree_outlined,
                  label: _subcategoryLabel,
                  selected: _subcategoryId != null,
                  onTap: _subcategories.isEmpty
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.l10n.selectCategoryFirst),
                            ),
                          );
                        }
                      : () => _pickFromList<Category>(
                          title: context.l10n.subCategory,
                          items: _subcategories,
                          label: (c) => c.name,
                          selected: _subcategories
                              .where((c) => c.id == _subcategoryId)
                              .firstOrNull,
                          onPicked: (c) {
                            setState(() => _subcategoryId = c?.id);
                            _load();
                          },
                        ),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  icon: Icons.sell_outlined,
                  label: _brandLabel,
                  selected: _brandId != null,
                  onTap: () => _pickFromList<Brand>(
                    title: context.l10n.brand,
                    items: _brands,
                    label: (b) => b.name,
                    selected: _brands
                        .where((b) => b.id == _brandId)
                        .firstOrNull,
                    onPicked: (b) {
                      setState(() => _brandId = b?.id);
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  icon: Icons.filter_alt_outlined,
                  label: _filterLabel,
                  selected: _stock != null || _recent,
                  onTap: _openFilterSheet,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Checkbox(
                          value: _showPurchaseRate,
                          onChanged: (v) =>
                              setState(() => _showPurchaseRate = v ?? true),
                          visualDensity: VisualDensity.compact,
                        ),
                        Text(
                          context.l10n.purchaseRate,
                          style: TextStyle(
                            color: _purchaseBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Checkbox(
                          value: _showSellRate,
                          onChanged: (v) =>
                              setState(() => _showSellRate = v ?? true),
                          visualDensity: VisualDensity.compact,
                        ),
                        Text(
                          context.l10n.sellRate,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    setState(() => _sort = v);
                    _load();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'name',
                      child: Text(context.l10n.name),
                    ),
                    PopupMenuItem(
                      value: 'brand',
                      child: Text(context.l10n.brand),
                    ),
                    PopupMenuItem(
                      value: 'category',
                      child: Text(context.l10n.category),
                    ),
                    PopupMenuItem(
                      value: 'purchase_high',
                      child: Text(context.l10n.highestPurchase),
                    ),
                    PopupMenuItem(
                      value: 'purchase_low',
                      child: Text(context.l10n.lowestPurchase),
                    ),
                    PopupMenuItem(
                      value: 'sell_high',
                      child: Text(context.l10n.highestSell),
                    ),
                    PopupMenuItem(
                      value: 'sell_low',
                      child: Text(context.l10n.lowestSell),
                    ),
                    PopupMenuItem(
                      value: 'stock',
                      child: Text(context.l10n.stock),
                    ),
                    PopupMenuItem(
                      value: 'latest',
                      child: Text(context.l10n.newest),
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      context.l10n.sortBy(_sortLabel),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _TableHeader(
            showPurchase: _showPurchaseRate,
            showSell: _showSellRate,
          ),
          Expanded(child: _buildList()),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    context.l10n.totalProducts(_total),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : () => _load(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(context.l10n.refresh),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _load(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    }
    if (_products.isEmpty) {
      return Center(child: Text(context.l10n.noProductsMatchSearch));
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 240) {
          _load(append: true);
        }
        return false;
      },
      child: ListView.separated(
        itemCount: _products.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i == _products.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final product = _products[i];
          return _ProductGroup(
            product: product,
            money: _money,
            showPurchase: _showPurchaseRate,
            showSell: _showSellRate,
            onTap: () => context.push('/owner/products/${product.id}'),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(label), const Icon(Icons.arrow_drop_down, size: 18)],
      ),
      onPressed: onTap,
      backgroundColor: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.showPurchase, required this.showSell});

  final bool showPurchase;
  final bool showSell;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);
    return Container(
      color: _headerGrey,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(context.l10n.productDetails, style: style),
          ),
          SizedBox(
            width: 64,
            child: Text(
              context.l10n.qty,
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
          if (showPurchase)
            SizedBox(
              width: 86,
              child: Text(
                context.l10n.purchaseRateWithRs,
                textAlign: TextAlign.right,
                style: style,
              ),
            ),
          if (showSell)
            SizedBox(
              width: 78,
              child: Text(
                context.l10n.sellRateWithRs,
                textAlign: TextAlign.right,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductGroup extends StatelessWidget {
  const _ProductGroup({
    required this.product,
    required this.money,
    required this.showPurchase,
    required this.showSell,
    required this.onTap,
  });

  final Product product;
  final NumberFormat money;
  final bool showPurchase;
  final bool showSell;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = (product.brand ?? '').trim();
    final categoryName =
        product.category?.parent?.name ?? product.category?.name;
    final small = Theme.of(context).textTheme.bodySmall;
    final variants = product.variants;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: product.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              const _ImageFallback(),
                        )
                      : const _ImageFallback(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductNameText(
                        product.name,
                        hindi: product.nameHi,
                        maxLines: 2,
                      ),
                      if (brand.isNotEmpty)
                        Text(context.l10n.brandColon(brand), style: small),
                      if ((categoryName ?? '').isNotEmpty)
                        Text(
                          context.l10n.categoryColon(categoryName ?? ''),
                          style: small,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (variants.isEmpty)
              _VariantLine(
                label: context.l10n.noVariants,
                qty: product.totalStock,
                unit: context.l10n.pcs,
                cost: null,
                sell: null,
                money: money,
                showPurchase: showPurchase,
                showSell: showSell,
                muted: true,
              )
            else
              for (var i = 0; i < variants.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                _VariantLine(
                  label: _variantLabel(
                    context,
                    variants[i],
                    variants.length > 1,
                  ),
                  qty: variants[i].stock,
                  unit: variants[i].unit,
                  cost: variants[i].costPrice,
                  sell: variants[i].price,
                  money: money,
                  showPurchase: showPurchase,
                  showSell: showSell,
                  inactive: !variants[i].isActive,
                ),
              ],
          ],
        ),
      ),
    );
  }

  static String _variantLabel(
    BuildContext context,
    ProductVariant variant,
    bool multiple,
  ) {
    final name = variant.displayName;
    if (name.isNotEmpty) return name;
    return multiple ? context.l10n.variant : context.l10n.stock;
  }
}

class _VariantLine extends StatelessWidget {
  const _VariantLine({
    required this.label,
    required this.qty,
    required this.unit,
    required this.cost,
    required this.sell,
    required this.money,
    required this.showPurchase,
    required this.showSell,
    this.inactive = false,
    this.muted = false,
  });

  final String label;
  final int qty;
  final String unit;
  final double? cost;
  final double? sell;
  final NumberFormat money;
  final bool showPurchase;
  final bool showSell;
  final bool inactive;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    final labelStyle = small?.copyWith(
      fontWeight: FontWeight.w600,
      color: muted || inactive ? Theme.of(context).colorScheme.outline : null,
    );
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.only(left: 60),
            child: Text(
              inactive ? context.l10n.labelInactive(label) : label,
              style: labelStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        SizedBox(
          width: 64,
          child: Column(
            children: [
              Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(unit, style: small),
            ],
          ),
        ),
        if (showPurchase)
          SizedBox(
            width: 86,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  cost == null ? '—' : money.format(cost),
                  style: const TextStyle(
                    color: _purchaseBlue,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.right,
                ),
                Text('/$unit', style: small, textAlign: TextAlign.right),
              ],
            ),
          ),
        if (showSell)
          SizedBox(
            width: 78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  sell == null ? '—' : money.format(sell),
                  style: const TextStyle(
                    color: _sellGreen,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.right,
                ),
                Text('/$unit', style: small, textAlign: TextAlign.right),
              ],
            ),
          ),
      ],
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      color: _headerGrey,
      child: const Icon(Icons.image_not_supported_outlined, size: 22),
    );
  }
}
