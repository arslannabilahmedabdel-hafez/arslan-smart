import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../auth/login_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';

/// الهيكل الرئيسي لواجهة العميل.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'المتجر',
    'سلة المشتريات',
    'طلباتي',
    'حسابي',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final AuthProvider auth = context.read<AuthProvider>();
    await context.read<CatalogProvider>().load();
    if (!mounted) return;
    await context.read<SettingsProvider>().load();
    if (!mounted) return;
    if (auth.userId != null) {
      await context.read<OrdersProvider>().loadMyOrders(auth.userId!);
    }
  }

  Future<void> _logout() async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد تسجيل الخروج من حسابك؟',
      confirmText: 'خروج',
    );
    if (!ok || !mounted) return;
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int cartCount = context.watch<CartProvider>().totalQuantity;
    final String appName = context.watch<SettingsProvider>().settings.appName;

    final List<Widget> pages = <Widget>[
      HomeScreen(onOpenCart: () => setState(() => _index = 1)),
      const CartScreen(),
      const MyOrdersScreen(),
      ProfileScreen(onLogout: _logout),
    ];

    return PopScope(
      canPop: _index != 0,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop && _index != 0) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: <Widget>[
              Text(
                _index == 0 ? appName : _titles[_index],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              if (_index == 0)
                const Text(
                  'تسوّق بذكاء وأناقة',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.metallicSilverDark,
                  ),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'السلة',
              onPressed: () => setState(() => _index = 1),
              icon: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const Icon(Icons.shopping_cart_outlined, size: 23),
                  if (cartCount > 0)
                    PositionedDirectional(
                      top: -6,
                      start: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          cartCount > 99 ? '99+' : '$cartCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkSurface
                : AppColors.lightSurface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E2C55)
                    : const Color(0xFFE1E7F3),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: BottomNavigationBar(
              currentIndex: _index,
              onTap: (int i) => setState(() => _index = i),
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.storefront_outlined),
                  activeIcon: Icon(Icons.storefront_rounded),
                  label: 'المتجر',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart_outlined),
                  activeIcon: Icon(Icons.shopping_cart_rounded),
                  label: 'السلة',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long_rounded),
                  label: 'طلباتي',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
