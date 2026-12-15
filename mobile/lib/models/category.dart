class Category {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final int? productsCount;
  final int? productsTotalCount;
  final Category? parent;
  final List<Category> children;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.isActive = true,
    this.productsCount,
    this.productsTotalCount,
    this.parent,
    this.children = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      isActive: json['is_active'] == true,
      productsCount: json['products_count'] as int?,
      productsTotalCount: json['products_total_count'] as int?,
      parent: json['parent'] is Map<String, dynamic>
          ? Category.fromJson(json['parent'] as Map<String, dynamic>)
          : null,
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => Category.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
