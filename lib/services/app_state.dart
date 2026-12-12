import 'package:flutter/material.dart';
import '../models/app_models.dart';

class AppState extends ChangeNotifier {
  String selectedWilaya = 'سطيف';
  String deliveryAddress = 'حي 1000 مسكن، وسط المدينة';
  bool isVipMember = false;
  int walletBalanceDzd = 1500;
  String appliedPromoCode = '';

  final Map<String, int> wilayaFees = {
    'سطيف': 250,
    'برج بوعريريج': 300,
    'الجزائر': 400,
    'وهران': 400,
    'قسنطينة': 350,
    'بجاية': 350,
  };

  final List<StoreItem> catalog = const [
    StoreItem(
      id: '1',
      name: 'طاكوس ملكي XL + مشروب',
      category: 'مطاعم',
      storeName: 'مطعم البهجة',
      priceDzd: 950,
    ),
    StoreItem(
      id: '2',
      name: 'بيتزا 4 فصول عائلية',
      category: 'مطاعم',
      storeName: 'بيتزا نابولي',
      priceDzd: 1400,
    ),
    StoreItem(
      id: '3',
      name: 'باقة خضر وفواكه طازجة (5 كغ)',
      category: 'سوبرماركت',
      storeName: 'أسواق الخير',
      priceDzd: 1800,
    ),
    StoreItem(
      id: '4',
      name: 'عطر رجالي فاخر 100ml (عرض حصري)',
      category: 'متاجر',
      storeName: 'بوتيك الأناقة',
      priceDzd: 4500,
      isVipExclusive: true,
    ),
    StoreItem(
      id: '5',
      name: 'سماعات لاسلكية Pro + توصيل فوري',
      category: 'إلكترونيات',
      storeName: 'تيك زون',
      priceDzd: 3900,
      isVipExclusive: true,
    ),
  ];

  final List<CartEntry> cart = [];
  final List<DeliveryOrder> orders = [];

  void setWilaya(String wilaya) {
    selectedWilaya = wilaya;
    notifyListeners();
  }

  void setAddress(String addr) {
    deliveryAddress = addr;
    notifyListeners();
  }

  void unlockVipMembership() {
    isVipMember = true;
    notifyListeners();
  }

  void topUpWallet(int amountDzd) {
    walletBalanceDzd += amountDzd;
    notifyListeners();
  }

  bool addToCart(StoreItem item) {
    if (item.isVipExclusive && !isVipMember) {
      return false;
    }
    final index = cart.indexWhere((e) => e.item.id == item.id);
    if (index >= 0) {
      cart[index].quantity++;
    } else {
      cart.add(CartEntry(item: item));
    }
    notifyListeners();
    return true;
  }

  void updateQuantity(String itemId, int delta) {
    final index = cart.indexWhere((e) => e.item.id == itemId);
    if (index >= 0) {
      cart[index].quantity += delta;
      if (cart[index].quantity <= 0) {
        cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void applyPromo(String code) {
    appliedPromoCode = code.trim().toUpperCase();
    notifyListeners();
  }

  int get subtotalDzd =>
      cart.fold(0, (sum, entry) => sum + (entry.item.priceDzd * entry.quantity));

  int get deliveryFeeDzd {
    if (cart.isEmpty) return 0;
    if (isVipMember) return 0;
    return wilayaFees[selectedWilaya] ?? 300;
  }

  int get discountDzd {
    if (appliedPromoCode == 'DZ2026') return 200;
    if (isVipMember && subtotalDzd >= 2000) return 300;
    return 0;
  }

  int get grandTotalDzd {
    final total = subtotalDzd + deliveryFeeDzd - discountDzd;
    return total < 0 ? 0 : total;
  }

  String? placeOrder({required String paymentMethod, required bool priority}) {
    if (cart.isEmpty) return 'السلة فارغة';
    if (priority && !isVipMember) {
      return 'التوصيل السريع ذو الأولوية متاح لأعضاء VIP فقط';
    }
    final total = grandTotalDzd;
    if (paymentMethod == 'محفظة التطبيق') {
      if (walletBalanceDzd < total) {
        return 'رصيد المحفظة غير كافٍ ($walletBalanceDzd د.ج)';
      }
      walletBalanceDzd -= total;
    }

    final newOrder = DeliveryOrder(
      id: 'DZ-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      wilaya: selectedWilaya,
      address: deliveryAddress,
      totalDzd: total,
      paymentMethod: paymentMethod,
      isPriority: priority,
      createdAt: DateTime.now(),
    );

    orders.insert(0, newOrder);
    cart.clear();
    appliedPromoCode = '';
    notifyListeners();
    return null;
  }

  void advanceOrderStatus(DeliveryOrder order) {
    if (order.status == OrderStatus.preparing) {
      order.status = OrderStatus.onTheWay;
    } else if (order.status == OrderStatus.onTheWay) {
      order.status = OrderStatus.delivered;
    }
    notifyListeners();
  }
}
