import 'package:flutter/material.dart';
import '../services/app_state.dart';

class CartScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOrderPlaced;

  const CartScreen({
    super.key,
    required this.state,
    required this.onOrderPlaced,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final promoController = TextEditingController();
  String paymentMethod = 'الدفع عند الاستلام (COD)';
  bool priorityDelivery = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;

    return Scaffold(
      appBar: AppBar(title: const Text('سلة الطلبات والدفع')),
      body: s.cart.isEmpty
          ? const Center(child: Text('السلة فارغة حالياً، أضف منتجاتك من الرئيسية'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...s.cart.map((entry) => Card(
                      child: ListTile(
                        title: Text(entry.item.name),
                        subtitle: Text(
                            '${entry.item.priceDzd * entry.quantity} د.ج'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  s.updateQuantity(entry.item.id, -1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${entry.quantity}'),
                            IconButton(
                              onPressed: () =>
                                  s.updateQuantity(entry.item.id, 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 12),

                // كود خصم
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: promoController,
                        decoration: const InputDecoration(
                          labelText: 'كود الخصم (جرب: DZ2026)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => s.applyPromo(promoController.text),
                      child: const Text('تطبيق'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // خيار التوصيل السريع VIP
                SwitchListTile(
                  title: const Text('توصيل فائق السرعة (أولوية VIP 👑)'),
                  subtitle: Text(s.isVipMember
                      ? 'مفعّل مجاناً ضمن اشتراكك'
                      : 'ميزة مدفوعة لأعضاء VIP فقط'),
                  value: priorityDelivery,
                  onChanged: (v) => setState(() => priorityDelivery = v),
                ),

                // طريقة الدفع
                DropdownButtonFormField<String>(
                  value: paymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'طريقة الدفع',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'الدفع عند الاستلام (COD)',
                        child: Text('الدفع عند الاستلام (COD)')),
                    DropdownMenuItem(
                        value: 'البطاقة الذهبية / CIB',
                        child: Text('البطاقة الذهبية / CIB')),
                    DropdownMenuItem(
                        value: 'محفظة التطبيق',
                        child: Text('محفظة التطبيق')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => paymentMethod = v);
                  },
                ),
                const SizedBox(height: 16),

                // ملخص الفاتورة
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _row('مجموع المنتجات:', '${s.subtotalDzd} د.ج'),
                        _row('رسوم التوصيل (${s.selectedWilaya}):',
                            s.isVipMember ? 'مجاني (VIP)' : '${s.deliveryFeeDzd} د.ج'),
                        _row('التخفيض:', '- ${s.discountDzd} د.ج'),
                        const Divider(),
                        _row('الإجمالي النهائي:', '${s.grandTotalDzd} د.ج',
                            bold: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    final error = s.placeOrder(
                      paymentMethod: paymentMethod,
                      priority: priorityDelivery,
                    );
                    if (error != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error)));
                    } else {
                      widget.onOrderPlaced();
                    }
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('تأكيد وإرسال الطلب الآن'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _row(String label, String val, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 17 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(val, style: style)],
      ),
    );
  }
}
