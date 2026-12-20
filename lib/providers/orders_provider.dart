import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../services/api.dart';
import '../services/order_service.dart';

/// إدارة الطلبات للعميل وللمدير.
class OrdersProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  List<OrderModel> _myOrders = <OrderModel>[];
  List<OrderModel> _allOrders = <OrderModel>[];
  bool _loading = false;
  bool _submitting = false;
  String? _error;
  String _statusFilter = 'all';

  List<OrderModel> get myOrders => _myOrders;
  List<OrderModel> get allOrders => _allOrders;
  bool get isLoading => _loading;
  bool get isSubmitting => _submitting;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  List<OrderModel> get filteredOrders {
    if (_statusFilter == 'all') return _allOrders;
    return _allOrders
        .where((OrderModel o) => o.status == _statusFilter)
        .toList();
  }

  int countByStatus(String status) =>
      _allOrders.where((OrderModel o) => o.status == status).length;

  double get revenue => _allOrders
      .where((OrderModel o) => o.status != 'cancelled')
      .fold<double>(0, (double sum, OrderModel o) => sum + o.total);

  void setFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> loadMyOrders(String customerId) async {
    if (!Api.isReady) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _myOrders = await _service.fetchMyOrders(customerId);
    } catch (e) {
      _error = _humanize(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllOrders() async {
    if (!Api.isReady) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _allOrders = await _service.fetchAllOrders();
    } catch (e) {
      _error = _humanize(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(String orderId, String status) async {
    try {
      await _service.updateOrderStatus(orderId, status);
      _allOrders = _allOrders
          .map((OrderModel o) => o.id == orderId ? o.copyWith(status: status) : o)
          .toList();
      _myOrders = _myOrders
          .map((OrderModel o) => o.id == orderId ? o.copyWith(status: status) : o)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      notifyListeners();
      return false;
    }
  }

  /// إرسال الطلب. يعيد رقم الطلب عند النجاح أو null عند الفشل.
  Future<String?> submitOrder({
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    _submitting = true;
    _error = null;
    notifyListeners();
    try {
      final Map<String, dynamic> result =
          await _service.createOrder(items: items, notes: notes);
      return (result['order_number'] as String?) ?? 'تم';
    } catch (e) {
      _error = _humanize(e);
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  String _humanize(Object e) {
    final String text = e.toString();
    if (text.contains('SocketException')) {
      return 'لا يوجد اتصال بالإنترنت.';
    }
    if (text.contains('INSUFFICIENT_STOCK')) {
      final List<String> parts = text.split('INSUFFICIENT_STOCK:');
      final String name = parts.length > 1 ? parts[1].split('"').first : '';
      return 'الكمية المطلوبة غير متوفرة للمنتج: $name';
    }
    if (text.contains('EMPTY_CART')) return 'السلة فارغة.';
    if (text.contains('PRODUCT_NOT_FOUND')) return 'أحد المنتجات لم يعد متوفراً.';
    if (text.contains('AUTH_REQUIRED')) return 'يجب تسجيل الدخول أولاً.';
    return 'تعذر إتمام العملية: ${text.replaceFirst('Exception: ', '')}';
  }
}
