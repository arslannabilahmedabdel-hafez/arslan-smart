import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product_model.dart';

/// سلة المشتريات (محلية على الجهاز ثم تُرسل عبر RPC لإنشاء الطلب).
class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = <String, CartItem>{};

  List<CartItem> get items => _items.values.toList();

  int get itemsCount => _items.length;

  int get totalQuantity =>
      _items.values.fold<int>(0, (int sum, CartItem i) => sum + i.quantity);

  double get totalPrice =>
      _items.values.fold<double>(0, (double sum, CartItem i) => sum + i.subtotal);

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  bool contains(String productId) => _items.containsKey(productId);

  void add(ProductModel product, {int quantity = 1}) {
    if (product.stock <= 0) return;
    final CartItem? existing = _items[product.id];
    if (existing != null) {
      final int newQuantity = existing.quantity + quantity;
      existing.quantity =
          newQuantity > product.stock ? product.stock : newQuantity;
    } else {
      _items[product.id] = CartItem(
        product: product,
        quantity: quantity > product.stock ? product.stock : quantity,
      );
    }
    notifyListeners();
  }

  void increment(String productId) {
    final CartItem? item = _items[productId];
    if (item == null) return;
    if (item.quantity >= item.product.stock) return;
    item.quantity += 1;
    notifyListeners();
  }

  void decrement(String productId) {
    final CartItem? item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      item.quantity -= 1;
    }
    notifyListeners();
  }

  void setQuantity(String productId, int quantity) {
    final CartItem? item = _items[productId];
    if (item == null) return;
    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      item.quantity =
          quantity > item.product.stock ? item.product.stock : quantity;
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// تجهيز بيانات الطلب بالشكل الذي تتوقعه دالة create_order.
  List<Map<String, dynamic>> toOrderPayload() {
    return _items.values
        .map((CartItem item) => <String, dynamic>{
              'product_id': item.product.id,
              'quantity': item.quantity,
            })
        .toList();
  }
}
