import 'category.dart';
import 'product_image.dart';
import 'product_variant.dart';
import 'shop.dart';
import 'shop_supplier.dart';

class Product {
  final int id;
  final int? shopId;
  final int? categoryId;
  final int? brandId;
  final int? supplierId;
  final String name;
  final String? nameHi;
  final String slug;
  final String? description;
  final String? brand;
  final String? hsnCode;
  final double marginPercent;
  final String status;
  final bool priceVisibleOnEshop;
  final List<ProductImage> images;
  final List<ProductVariant> variants;
  final Category? category;
  final Shop? shop;
  final ShopSupplier? supplier;

  Product({
    required this.id,
    this.shopId,
    this.categoryId,
    this.brandId,
    this.supplierId,
    required this.name,
    this.nameHi,
    required this.slug,
    this.description,
    this.brand,
    this.hsnCode,
    this.marginPercent = 0,
    this.status = 'published',
    this.priceVisibleOnEshop = false,
    this.images = const [],
    this.variants = const [],
    this.category,
    this.shop,
    this.supplier,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    String? brandValue;
    final dynamic rawBrand = json['brand'];
    if (rawBrand is String) {
      brandValue = rawBrand;
    } else if (rawBrand is Map<String, dynamic>) {
      brandValue = rawBrand['name'] as String?;
    }

    final brandId =
        json['brand_id'] as int? ??
        (json['brand'] is Map<String, dynamic>
            ? (json['brand']['id'] as int?)
            : null);

    return Product(
      id: json['id'] as int,
      shopId: json['shop_id'] as int?,
      categoryId: json['category_id'] as int?,
      brandId: brandId,
      supplierId:
          json['supplier_id'] as int? ??
          (json['supplier'] is Map<String, dynamic>
              ? (json['supplier']['id'] as int?)
              : null),
      name: json['name'] as String,
      nameHi: json['name_hi'] as String?,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      brand: brandValue,
      hsnCode: json['hsn_code'] as String?,
      marginPercent: _toDouble(json['margin_percent']),
      status: json['status'] as String? ?? 'published',
      priceVisibleOnEshop: _toBool(json['price_visible_on_eshop']),
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => ProductImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      variants:
          (json['variants'] as List<dynamic>?)
              ?.map((e) => ProductVariant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      category: json['category'] != null
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      shop: json['shop'] != null
          ? Shop.fromJson(json['shop'] as Map<String, dynamic>)
          : null,
      supplier: json['supplier'] is Map<String, dynamic>
          ? ShopSupplier.fromJson(json['supplier'] as Map<String, dynamic>)
          : null,
    );
  }

  ProductVariant? get catalogueVariant {
    for (final variant in variants) {
      if (variant.isActive) return variant;
    }
    return variants.isNotEmpty ? variants.first : null;
  }

  int get totalStock => variants.fold(0, (sum, variant) => sum + variant.stock);

  ProductImage? get primaryImage {
    final primary = images.where((i) => i.isPrimary).toList();
    if (primary.isNotEmpty) return primary.first;
    return images.isNotEmpty ? images.first : null;
  }

  ProductVariant? get lowestPriceVariant =>
      variants.isNotEmpty ? variants.first : null;

  String? get imageUrl => primaryImage?.fullUrl;

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    return false;
  }
}
