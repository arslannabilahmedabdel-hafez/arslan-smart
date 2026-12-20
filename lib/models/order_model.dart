class OrderItemModel {
  final String id;
  final String orderId;
  final String? productId;
  final String productName;
  final String? productImage;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productName,
    this.productImage,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    final double unitPrice = (map['unit_price'] as num?)?.toDouble() ?? 0;
    final int quantity = (map['quantity'] as num?)?.toInt() ?? 0;
    String? image;
    final dynamic nested = map['products'];
    if (nested is Map) image = nested['image_url'] as String?;

    return OrderItemModel(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      productId: map['product_id'] as String?,
      productName: (map['product_name'] ?? '') as String,
      productImage: image,
      unitPrice: unitPrice,
      quantity: quantity,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? unitPrice * quantity,
    );
  }

  Map<String, dynamic> toInsertMap() => <String, dynamic>{
        'order_id': orderId,
        'product_id': productId,
        'product_name': productName,
        'unit_price': unitPrice,
        'quantity': quantity,
      };
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerId;
  final String? customerName;
  final String? customerPhone;
  final String status; // pending | completed | cancelled
  final double total;
  final String? notes;
  final DateTime? createdAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    this.customerName,
    this.customerPhone,
    required this.status,
    required this.total,
    this.notes,
    this.createdAt,
    this.items = const <OrderItemModel>[],
  });

  int get itemsCount =>
      items.fold<int>(0, (int sum, OrderItemModel item) => sum + item.quantity);

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    String? name;
    String? phone;
    final dynamic profile = map['profiles'];
    if (profile is Map) {
      name = profile['full_name'] as String?;
      phone = profile['phone'] as String?;
    }

    final List<OrderItemModel> items = <OrderItemModel>[];
    final dynamic rawItems = map['order_items'];
    if (rawItems is List) {
      for (final dynamic item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(OrderItemModel.fromMap(item));
        } else if (item is Map) {
          items.add(OrderItemModel.fromMap(Map<String, dynamic>.from(item)));
        }
      }
    }

    return OrderModel(
      id: map['id'] as String,
      orderNumber: (map['order_number'] ?? '') as String,
      customerId: map['customer_id'] as String,
      customerName: name,
      customerPhone: phone,
      status: (map['status'] ?? 'pending') as String,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())?.toLocal()
          : null,
      items: items,
    );
  }

  OrderModel copyWith({String? status}) => OrderModel(
        id: id,
        orderNumber: orderNumber,
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        status: status ?? this.status,
        total: total,
        notes: notes,
        createdAt: createdAt,
        items: items,
      );
}
