class ProductModel {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String? categoryId;
  final String? categoryName;
  final int stock;
  final String? imageUrl;
  final bool isActive;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.categoryId,
    this.categoryName,
    this.stock = 0,
    this.imageUrl,
    this.isActive = true,
    this.createdAt,
  });

  bool get inStock => stock > 0;

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    String? categoryName;
    final dynamic nested = map['categories'];
    if (nested is Map) {
      categoryName = nested['name'] as String?;
    } else if (nested is List && nested.isNotEmpty && nested.first is Map) {
      categoryName = (nested.first as Map)['name'] as String?;
    }

    return ProductModel(
      id: map['id'] as String,
      name: (map['name'] ?? '') as String,
      description: map['description'] as String?,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      categoryId: map['category_id'] as String?,
      categoryName: categoryName,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      imageUrl: map['image_url'] as String?,
      isActive: (map['is_active'] as bool?) ?? true,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() => <String, dynamic>{
        'name': name,
        'description': description,
        'price': price,
        'category_id': categoryId,
        'stock': stock,
        'image_url': imageUrl,
        'is_active': isActive,
      };

  Map<String, dynamic> toUpdateMap() => toInsertMap();

  ProductModel copyWith({
    String? name,
    String? description,
    double? price,
    String? categoryId,
    String? categoryName,
    int? stock,
    String? imageUrl,
    bool? isActive,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
