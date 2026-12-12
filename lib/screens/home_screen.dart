import 'package:flutter/material.dart';
import '../services/app_state.dart';

class HomeScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenVip;

  const HomeScreen({super.key, required this.state, required this.onOpenVip});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', 'مطاعم', 'سوبرماركت', 'متاجر', 'إلكترونيات'];
    final items = selectedCategory == 'الكل'
        ? widget.state.catalog
        : widget.state.catalog
            .where((e) => e.category == selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('DZ Express - التوصيل السريع'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Chip(
              label: Text(
                widget.state.isVipMember ? 'عضو VIP 👑' : 'حساب عادي',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // اختيار الولاية والعنوان
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: widget.state.selectedWilaya,
                    decoration: const InputDecoration(
                      labelText: 'اختر الولاية',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                    items: widget.state.wilayaFees.keys
                        .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) widget.state.setWilaya(v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: widget.state.deliveryAddress,
                    decoration: const InputDecoration(
                      labelText: 'العنوان الدقيق للتوصيل',
                      prefixIcon: Icon(Icons.home_work_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: widget.state.setAddress,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // شريط التصنيفات
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = categories[i];
                final selected = cat == selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // قائمة المنتجات والمتاجر
          ...items.map((item) {
            final locked = item.isVipExclusive && !widget.state.isVipMember;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: locked ? Colors.amber.shade700 : Colors.green,
                  child: Icon(
                    locked ? Icons.lock : Icons.fastfood,
                    color: Colors.white,
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(child: Text(item.name)),
                    if (item.isVipExclusive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade800,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'VIP فقط',
                          style: TextStyle(fontSize: 11, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                subtitle: Text('${item.storeName} • ${item.priceDzd} د.ج'),
                trailing: ElevatedButton(
                  onPressed: () {
                    final added = widget.state.addToCart(item);
                    if (!added) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'هذا العرض مغلق! فعّل عضوية VIP لفتحه.'),
                          action: SnackBarAction(
                            label: 'فتح VIP',
                            onPressed: widget.onOpenVip,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تمت إضافة ${item.name} للسلة')),
                      );
                    }
                  },
                  child: Text(locked ? 'فتح 🔒' : 'إضافة'),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
