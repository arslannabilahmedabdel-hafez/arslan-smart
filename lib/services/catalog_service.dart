import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'api.dart';

/// خدمة الأصناف والتصنيفات (قراءة للجميع + عمليات إدارة كاملة للمدير).
class CatalogService {
  SupabaseClient get _client => Api.client;

  // ── التصنيفات ───────────────────────────────────────────────────────────
  Future<List<CategoryModel>> fetchCategories() async {
    final List<dynamic> data = await _client
        .from('categories')
        .select()
        .order('sort_order', ascending: true)
        .order('name', ascending: true);
    return data
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromMap)
        .toList();
  }

  Future<CategoryModel> createCategory({
    required String name,
    String? description,
    int sortOrder = 0,
  }) async {
    final Map<String, dynamic> data = await _client
        .from('categories')
        .insert(<String, dynamic>{
          'name': name.trim(),
          'description': description?.trim(),
          'sort_order': sortOrder,
        })
        .select()
        .single();
    return CategoryModel.fromMap(data);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _client
        .from('categories')
        .update(category.toUpdateMap())
        .eq('id', category.id);
  }

  Future<void> deleteCategory(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }

  // ── المنتجات ────────────────────────────────────────────────────────────
  Future<List<ProductModel>> fetchProducts({bool onlyActive = false}) async {
    PostgrestFilterBuilder<PostgrestList> query =
        _client.from('products').select('*, categories(name)');
    if (onlyActive) {
      query = query.eq('is_active', true);
    }
    final List<dynamic> data =
        await query.order('created_at', ascending: false);
    return data
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromMap)
        .toList();
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    final Map<String, dynamic> data = await _client
        .from('products')
        .insert(product.toInsertMap())
        .select('*, categories(name)')
        .single();
    return ProductModel.fromMap(data);
  }

  Future<void> updateProduct(ProductModel product) async {
    await _client
        .from('products')
        .update(product.toUpdateMap())
        .eq('id', product.id);
  }

  Future<void> deleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
  }

  Future<void> toggleProductActive(String id, bool isActive) async {
    await _client
        .from('products')
        .update(<String, dynamic>{'is_active': isActive}).eq('id', id);
  }

  // ── رفع الصور ───────────────────────────────────────────────────────────
  Future<String> uploadProductImage(Uint8List bytes, String fileName) async {
    final String cleanName = fileName.replaceAll(RegExp(r'[^\w\.\-]'), '_');
    final String path =
        'products/${DateTime.now().millisecondsSinceEpoch}_$cleanName';
    await _client.storage.from(SupabaseConfig.productBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, cacheControl: '3600'),
        );
    return _client.storage
        .from(SupabaseConfig.productBucket)
        .getPublicUrl(path);
  }

  Future<String> uploadLogo(Uint8List bytes, String fileName) async {
    final String cleanName = fileName.replaceAll(RegExp(r'[^\w\.\-]'), '_');
    final String path =
        'branding/${DateTime.now().millisecondsSinceEpoch}_$cleanName';
    await _client.storage.from(SupabaseConfig.productBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, cacheControl: '3600'),
        );
    return _client.storage
        .from(SupabaseConfig.productBucket)
        .getPublicUrl(path);
  }
}
