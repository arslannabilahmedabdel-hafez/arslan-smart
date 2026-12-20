import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_chip.dart';

/// الصفحة الرئيسية للوحة التحكم: إحصائيات سريعة + أحدث الطلبات.
class AdminDashboardScreen extends StatelessWidget {
  final void Function(int index) onNavigate;

  const AdminDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final OrdersProvider orders = context.watch<OrdersProvider>();
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final String adminName =
        context.watch<AuthProvider>().profile?.displayName ?? 'المدير';

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          catalog.load(showLoader: false),
          orders.loadAllOrders(),
        ]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          _WelcomeCard(name: adminName, currency: currency, revenue: orders.revenue),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: <Widget>[
              StatCard(
                label: 'عدد الأصناف',
                value: AppUtils.number(catalog.totalProducts),
                icon: Icons.inventory_2_rounded,
                color: AppColors.electricBlue,
              ),
              StatCard(
                label: 'عدد التصنيفات',
                value: AppUtils.number(catalog.totalCategories),
                icon: Icons.category_rounded,
                color: const Color(0xFF8B5CF6),
              ),
              StatCard(
                label: 'العملاء المسجلون',
                value: AppUtils.number(orders.allOrders
                    .map((OrderModel o) => o.customerId)
                    .toSet()
                    .length),
                icon: Icons.people_alt_rounded,
                color: AppColors.success,
              ),
              StatCard(
                label: 'إجمالي الطلبات',
                value: AppUtils.number(orders.allOrders.length),
                icon: Icons.shopping_bag_rounded,
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _StatusSummary(orders: orders),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'أحدث الطلبات',
            actionText: 'عرض الكل',
            onAction: () => onNavigate(3),
          ),
          const SizedBox(height: 8),
          if (orders.allOrders.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 34),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF1E2C55)
                      : const Color(0xFFE1E7F3),
                ),
              ),
              child: Column(
                children: <Widget>[
                  const Icon(Icons.receipt_long_outlined,
                      size: 38, color: AppColors.metallicSilverDark),
                  const SizedBox(height: 10),
                  Text('لا توجد طلبات بعد', style: theme.textTheme.bodySmall),
                ],
              ),
            )
          else
            ...orders.allOrders.take(4).map(
                  (OrderModel order) => _RecentOrderTile(
                    order: order,
                    currency: currency,
                    onTap: () => onNavigate(3),
                  ),
                ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'إجراءات سريعة'),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_box_rounded,
                  label: 'إضافة صنف',
                  onTap: () => onNavigate(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.create_new_folder_rounded,
                  label: 'تصنيف جديد',
                  onTap: () => onNavigate(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.tune_rounded,
                  label: 'الإعدادات',
                  onTap: () => onNavigate(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final String name;
  final String currency;
  final double revenue;

  const _WelcomeCard({
    required this.name,
    required this.currency,
    required this.revenue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.darkCardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.electricBlue.withOpacity(0.30)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.electricBlue.withOpacity(0.18),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: AppColors.electricBlueLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'مرحباً، $name',
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'لديك صلاحيات كاملة على المتجر',
                      style: TextStyle(
                        color: AppColors.metallicSilver,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.metallicSilverDark.withOpacity(0.25),
              ),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.metallicSilver,
                  size: 18,
                ),
                const SizedBox(width: 10),
                const Text(
                  'إجمالي المبيعات',
                  style: TextStyle(
                    color: AppColors.metallicSilver,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  AppUtils.money(revenue, currency: currency),
                  style: const TextStyle(
                    color: AppColors.electricBlueLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummary extends StatelessWidget {
  final OrdersProvider orders;

  const _StatusSummary({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatusBox(
            label: 'قيد الانتظار',
            count: orders.countByStatus('pending'),
            color: AppColors.pending,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatusBox(
            label: 'مكتمل',
            count: orders.countByStatus('completed'),
            color: AppColors.completed,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatusBox(
            label: 'ملغي',
            count: orders.countByStatus('cancelled'),
            color: AppColors.cancelled,
          ),
        ),
      ],
    );
  }
}

class _StatusBox extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusBox({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.30)),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.metallicSilverDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  final OrderModel order;
  final String currency;
  final VoidCallback onTap;

  const _RecentOrderTile({
    required this.order,
    required this.currency,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.electricBlue.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            size: 19,
            color: AppColors.electricBlue,
          ),
        ),
        title: Text(
          order.orderNumber,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${order.customerName ?? 'عميل'} • ${AppUtils.timeAgo(order.createdAt)}',
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              AppUtils.money(order.total, currency: currency),
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.electricBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            StatusChip(status: order.status),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF1E2C55)
                : const Color(0xFFE1E7F3),
          ),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, color: AppColors.electricBlue, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
