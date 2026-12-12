import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';

class TrackingScreen extends StatelessWidget {
  final AppState state;

  const TrackingScreen({super.key, required this.state});

  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return 'قيد التحضير في المتجر 🍳';
      case OrderStatus.onTheWay:
        return 'السائق في الطريق إليك 🛵';
      case OrderStatus.delivered:
        return 'تم التوصيل بنجاح ✅';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تتبع طلباتي')),
      body: state.orders.isEmpty
          ? const Center(child: Text('لا توجد طلبات مسجلة بعد'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.orders.length,
              itemBuilder: (_, i) {
                final order = state.orders[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('طلب رقم: ${order.id}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            if (order.isPriority)
                              const Chip(label: Text('أولوية VIP ⚡')),
                          ],
                        ),
                        Text('الوجهة: ${order.wilaya} - ${order.address}'),
                        Text(
                            'المبلغ: ${order.totalDzd} د.ج (${order.paymentMethod})'),
                        const SizedBox(height: 8),
                        Text(
                          'الحالة: ${_statusText(order.status)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        if (order.status != OrderStatus.delivered)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => state.advanceOrderStatus(order),
                              child: const Text('محاكاة تحديث حالة السائق >'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
