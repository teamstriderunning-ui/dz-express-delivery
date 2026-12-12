import 'package:flutter/material.dart';
import '../services/app_state.dart';

class VipScreen extends StatelessWidget {
  final AppState state;

  const VipScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('باقة VIP والمحفظة الرقمية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // بطاقة المحفظة
          Card(
            color: Colors.green.shade900,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('رصيد محفظتك الحالي',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text(
                    '${state.walletBalanceDzd} د.ج',
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      state.topUpWallet(2000);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('تم شحن المحفظة بـ 2000 د.ج بنجاح')),
                      );
                    },
                    icon: const Icon(Icons.add_card),
                    label: const Text('شحن +2000 د.ج (الذهبية / CIB)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // بطاقة الاشتراك المدفوع VIP
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'عضوية DZ Express VIP 👑',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• توصيل مجاني 100% لجميع الولايات طوال الشهر'),
                  const Text('• فتح المتاجر والعروض الحصرية المغلقة 🔒'),
                  const Text('• أولوية التوصيل السريع خلال أقل من 30 دقيقة'),
                  const Text('• خصم تلقائي 300 د.ج على الطلبات فوق 2000 د.ج'),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.isVipMember
                          ? null
                          : () {
                              state.unlockVipMembership();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'مبروك! تم فتح جميع ميزات VIP بنجاح 🎉')),
                              );
                            },
                      child: Text(state.isVipMember
                          ? 'عضوية VIP مفعّلة بالكامل ✅'
                          : 'تفعيل الباقة المدفوعة الآن (990 د.ج / شهر)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
