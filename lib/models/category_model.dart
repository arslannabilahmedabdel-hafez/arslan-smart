class CategoryModel {
  final String id;
  final String name;
  final String? description;
  final int sortOrder;
  final DateTime? createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.sortOrder = 0,
    this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: (map['name'] ?? '') as String,
      description: map['description'] as String?,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() => <String, dynamic>{
        'name': name,
        'description': description,
        'sort_order': sortOrder,
      };

  Map<String, dynamic> toUpdateMap() => toInsertMap();

  CategoryModel copyWith({
    String? name,
    String? description,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
    );
  }
}
