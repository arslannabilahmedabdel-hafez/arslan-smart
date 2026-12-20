import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/api.dart';
import '../services/catalog_service.dart';

/// إدارة الأصناف والتصنيفات مع البحث والفلترة الفورية.
class CatalogProvider extends ChangeNotifier {
  final CatalogService _service = CatalogService();

  List<ProductModel> _products = <ProductModel>[];
  List<CategoryModel> _categories = <CategoryModel>[];
  bool _loading = false;
  String? _error;
  String _query = '';
  String? _selectedCategoryId;

  List<ProductModel> get products => _products;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _loading;
  String? get error => _error;
  String get query => _query;
  String? get selectedCategoryId => _selectedCategoryId;

  /// القائمة بعد تطبيق البحث والتصنيف.
  List<ProductModel> get filteredProducts {
    final String q = _query.trim().toLowerCase();
    return _products.where((ProductModel product) {
      final bool matchesCategory = _selectedCategoryId == null ||
          product.categoryId == _selectedCategoryId;
      if (!matchesCategory) return false;
      if (q.isEmpty) return true;
      return product.name.toLowerCase().contains(q) ||
          (product.description ?? '').toLowerCase().contains(q) ||
          (product.categoryName ?? '').toLowerCase().contains(q);
    }).toList();
  }

  /// منتجات متاحة للعملاء فقط (نشطة ومتوفرة).
  List<ProductModel> get activeProducts =>
      _products.where((ProductModel p) => p.isActive).toList();

  int get totalProducts => _products.length;
  int get totalCategories => _categories.length;
  int get outOfStockCount =>
      _products.where((ProductModel p) => p.stock <= 0).length;

  CategoryModel? categoryById(String? id) {
    if (id == null) return null;
    for (final CategoryModel category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  int productsCountInCategory(String categoryId) =>
      _products.where((ProductModel p) => p.categoryId == categoryId).length;

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void filterByCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _selectedCategoryId = null;
    notifyListeners();
  }

  Future<void> load({bool showLoader = true}) async {
    if (!Api.isReady) return;
    if (showLoader) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final List<dynamic> result = await Future.wait<dynamic>(<Future<dynamic>>[
        _service.fetchProducts(),
        _service.fetchCategories(),
      ]);
      _products = result[0] as List<ProductModel>;
      _categories = result[1] as List<CategoryModel>;
      _error = null;
    } catch (e) {
      _error = _humanize(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    try {
      final ProductModel created = await _service.createProduct(product);
      _products = <ProductModel>[created, ..._products];
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      await _service.updateProduct(product);
      _products = _products
          .map((ProductModel p) => p.id == product.id ? product : p)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _service.deleteProduct(id);
      _products = _products.where((ProductModel p) => p.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleProduct(ProductModel product) async {
    try {
      await _service.toggleProductActive(product.id, !product.isActive);
      _products = _products
          .map((ProductModel p) =>
              p.id == product.id ? p.copyWith(isActive: !p.isActive) : p)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addCategory(CategoryModel category) async {
    try {
      final CategoryModel created = await _service.createCategory(
        name: category.name,
        description: category.description,
        sortOrder: category.sortOrder,
      );
      _categories = <CategoryModel>[..._categories, created];
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(CategoryModel category) async {
    try {
      await _service.updateCategory(category);
      _categories = _categories
          .map((CategoryModel c) => c.id == category.id ? category : c)
          .toList();
      _products = _products
          .map((ProductModel p) => p.categoryId == category.id
              ? p.copyWith(categoryName: category.name)
              : p)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      await _service.deleteCategory(id);
      _categories =
          _categories.where((CategoryModel c) => c.id != id).toList();
      _products = _products
          .map((ProductModel p) =>
              p.categoryId == id ? p.copyWith(categoryId: null) : p)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  Future<String?> uploadImage(Uint8List bytes, String fileName) async {
    try {
      return await _service.uploadProductImage(bytes, fileName);
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _humanize(Object e) {
    final String text = e.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'لا يوجد اتصال بالإنترنت.';
    }
    if (text.contains('row-level security') || text.contains('policy')) {
      return 'لا تملك صلاحية تنفيذ هذه العملية.';
    }
    if (text.contains('duplicate key')) {
      return 'هذا العنصر موجود مسبقاً.';
    }
    return 'حدث خطأ: ${text.replaceFirst('Exception: ', '')}';
  }
}
