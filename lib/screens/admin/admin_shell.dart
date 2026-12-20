import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import 'admin_categories_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_settings_screen.dart';
import '../auth/login_screen.dart';

/// الهيكل الرئيسي للوحة تحكم المدير مع شريط تنقل سفلي.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'لوحة التحكم',
    'إدارة الأصناف',
    'التصنيفات',
    'الطلبات',
    'الإعدادات',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    await Future.wait<void>(<Future<void>>[
      context.read<CatalogProvider>().load(),
      context.read<OrdersProvider>().loadAllOrders(),
      context.read<SettingsProvider>().load(),
    ]);
  }

  Future<void> _confirmLogout() async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد الخروج من حساب المدير؟',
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
    final String appName = context.watch<SettingsProvider>().settings.appName;

    final List<Widget> pages = <Widget>[
      AdminDashboardScreen(onNavigate: (int i) => setState(() => _index = i)),
      const AdminProductsScreen(),
      const AdminCategoriesScreen(),
      const AdminOrdersScreen(),
      const AdminSettingsScreen(),
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: <Widget>[
              Text(
                _titles[_index],
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                appName,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.metallicSilverDark,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton(
                tooltip: 'تسجيل الخروج',
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout_rounded, size: 22),
              ),
            ),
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
              items: <BottomNavigationBarItem>[
                const BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(Icons.dashboard_rounded),
                  label: 'الرئيسية',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2_outlined),
                  activeIcon: Icon(Icons.inventory_2_rounded),
                  label: 'الأصناف',
                  backgroundColor: Colors.transparent,
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.category_outlined),
                  activeIcon: Icon(Icons.category_rounded),
                  label: 'التصنيفات',
                  backgroundColor: Colors.transparent,
                ),
                BottomNavigationBarItem(
                  icon: _BadgeIcon(
                    icon: Icons.receipt_long_outlined,
                    count: context.watch<OrdersProvider>().countByStatus('pending'),
                  ),
                  activeIcon: const Icon(Icons.receipt_long_rounded),
                  label: 'الطلبات',
                  backgroundColor: Colors.transparent,
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined),
                  activeIcon: Icon(Icons.settings_rounded),
                  label: 'الإعدادات',
                  backgroundColor: Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;

  const _BadgeIcon({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(icon),
        PositionedDirectional(
          top: -4,
          start: -8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
