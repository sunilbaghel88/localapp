class ShopSupplier {
  final int id;
  final int shopId;
  final String name;
  final String? gstin;
  final double defaultMarginPercent;
  final int productsCount;

  ShopSupplier({
    required this.id,
    required this.shopId,
    required this.name,
    this.gstin,
    this.defaultMarginPercent = 0,
    this.productsCount = 0,
  });

  factory ShopSupplier.fromJson(Map<String, dynamic> json) {
    return ShopSupplier(
      id: json['id'] as int,
      shopId: json['shop_id'] as int,
      name: (json['name'] ?? '').toString(),
      gstin: json['gstin'] as String?,
      defaultMarginPercent: _toDouble(json['default_margin_percent']),
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
    );
  }

  String get marginLabel {
    if (defaultMarginPercent == defaultMarginPercent.roundToDouble()) {
      return '${defaultMarginPercent.toStringAsFixed(0)}%';
    }
    return '${defaultMarginPercent.toStringAsFixed(2)}%';
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
