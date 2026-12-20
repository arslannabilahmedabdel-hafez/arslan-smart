import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/order_model.dart';
import '../models/user_profile.dart';
import 'api.dart';

class DashboardStats {
  final int products;
  final int categories;
  final int customers;
  final int orders;
  final double revenue;

  const DashboardStats({
    this.products = 0,
    this.categories = 0,
    this.customers = 0,
    this.orders = 0,
    this.revenue = 0,
  });
}

class OrderService {
  SupabaseClient get _client => Api.client;

  /// إنشاء طلب بشكل آمن عبر دالة PostgreSQL (تحسب الإجمالي وتخصم المخزون).
  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    final dynamic result = await _client.rpc(
      'create_order',
      params: <String, dynamic>{
        'p_items': items,
        'p_notes': notes,
      },
    );
    if (result is Map<String, dynamic>) return result;
    if (result is Map) return Map<String, dynamic>.from(result);
    return <String, dynamic>{};
  }

  Future<List<OrderModel>> fetchMyOrders(String customerId) async {
    final List<dynamic> data = await _client
        .from('orders')
        .select('*, order_items(*, products(image_url))')
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);
    return data
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromMap)
        .toList();
  }

  Future<List<OrderModel>> fetchAllOrders({String? status}) async {
    PostgrestFilterBuilder<PostgrestList> query = _client
        .from('orders')
        .select('*, order_items(*, products(image_url)), profiles(full_name, phone)');
    if (status != null && status != 'all') {
      query = query.eq('status', status);
    }
    final List<dynamic> data =
        await query.order('created_at', ascending: false);
    return data
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromMap)
        .toList();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _client
        .from('orders')
        .update(<String, dynamic>{'status': status}).eq('id', orderId);
  }

  Future<List<UserProfile>> fetchCustomers() async {
    final List<dynamic> data = await _client
        .from('profiles')
        .select()
        .eq('role', 'customer')
        .order('created_at', ascending: false);
    return data
        .whereType<Map<String, dynamic>>()
        .map(UserProfile.fromMap)
        .toList();
  }

  Future<DashboardStats> fetchStats() async {
    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      _client.from('products').select('id').count(CountOption.exact),
      _client.from('categories').select('id').count(CountOption.exact),
      _client.from('profiles').select('id').count(CountOption.exact),
      _client.from('orders').select('id, total'),
    ]);

    int products = 0;
    int categories = 0;
    int customers = 0;
    int orders = 0;
    double revenue = 0;

    if (results[0] is PostgrestResponse) {
      products = (results[0] as PostgrestResponse).count;
    }
    if (results[1] is PostgrestResponse) {
      categories = (results[1] as PostgrestResponse).count;
    }
    if (results[2] is PostgrestResponse) {
      customers = (results[2] as PostgrestResponse).count;
    }
    final dynamic ordersResult = results[3];
    if (ordersResult is List) {
      orders = ordersResult.length;
      for (final dynamic row in ordersResult) {
        if (row is Map && row['total'] is num) {
          revenue += (row['total'] as num).toDouble();
        }
      }
    }

    return DashboardStats(
      products: products,
      categories: categories,
      customers: customers,
      orders: orders,
      revenue: revenue,
    );
  }
}
