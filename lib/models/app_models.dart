class StoreItem {
  final String id;
  final String name;
  final String category;
  final String storeName;
  final int priceDzd;
  final bool isVipExclusive;

  const StoreItem({
    required this.id,
    required this.name,
    required this.category,
    required this.storeName,
    required this.priceDzd,
    this.isVipExclusive = false,
  });
}

class CartEntry {
  final StoreItem item;
  int quantity;

  CartEntry({required this.item, this.quantity = 1});
}

enum OrderStatus { preparing, onTheWay, delivered }

class DeliveryOrder {
  final String id;
  final String wilaya;
  final String address;
  final int totalDzd;
  final String paymentMethod;
  final bool isPriority;
  OrderStatus status;
  final DateTime createdAt;

  DeliveryOrder({
    required this.id,
    required this.wilaya,
    required this.address,
    required this.totalDzd,
    required this.paymentMethod,
    required this.isPriority,
    this.status = OrderStatus.preparing,
    required this.createdAt,
  });
}
