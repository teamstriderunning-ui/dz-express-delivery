import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'tracking_screen.dart';
import 'vip_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final AppState state = AppState();
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    state.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        state: state,
        onOpenVip: () => setState(() => currentIndex = 3),
      ),
      CartScreen(
        state: state,
        onOrderPlaced: () => setState(() => currentIndex = 2),
      ),
      TrackingScreen(state: state),
      VipScreen(state: state),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: screens[currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (i) => setState(() => currentIndex = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.storefront),
              label: 'المتاجر',
            ),
            NavigationDestination(
              icon: Badge(
                label: Text('${state.cart.length}'),
                isLabelVisible: state.cart.isNotEmpty,
                child: const Icon(Icons.shopping_cart),
              ),
              label: 'السلة',
            ),
            const NavigationDestination(
              icon: Icon(Icons.delivery_dining),
              label: 'تتبع الطلب',
            ),
            const NavigationDestination(
              icon: Icon(Icons.workspace_premium),
              label: 'VIP والمحفظة',
            ),
          ],
        ),
      ),
    );
  }
}
