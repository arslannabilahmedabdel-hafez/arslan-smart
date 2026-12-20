import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/status_chip.dart';

/// إدارة الطلبات الواردة وتغيير حالتها.
class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  static const List<Map<String, String>> _filters = <Map<String, String>>[
    <String, String>{'key': 'all', 'label': 'الكل'},
    <String, String>{'key': 'pending', 'label': 'قيد الانتظار'},
    <String, String>{'key': 'completed', 'label': 'مكتمل'},
    <String, String>{'key': 'cancelled', 'label': 'ملغي'},
  ];

  @override
  Widget build(BuildContext context) {
    final OrdersProvider orders = context.watch<OrdersProvider>();
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final List<OrderModel> list = orders.filteredOrders;

    return Column(
      children: <Widget>[
        SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final Map<String, String> filter = _filters[index];
              final bool selected = orders.statusFilter == filter['key'];
              return ChoiceChip(
                label: Text(
                  filter['label']!,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected
                        ? Colors.white
                        : Theme.of(context).textTheme.labelMedium?.color,
                  ),
                ),
                selected: selected,
                onSelected: (_) => orders.setFilter(filter['key']!),
                showCheckmark: false,
                selectedColor: AppColors.electricBlue,
                backgroundColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: selected
                        ? Colors.transparent
                        : AppColors.metallicSilverDark.withOpacity(0.30),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: orders.isLoading
              ? const ListSkeleton(count: 5, height: 120)
              : list.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'لا توجد طلبات',
                      subtitle: 'ستظهر هنا الطلبات الواردة من العملاء',
                    )
                  : RefreshIndicator(
                      onRefresh: () => context.read<OrdersProvider>().loadAllOrders(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (BuildContext context, int index) =>
                            _OrderCard(order: list[index], currency: currency),
                      ),
                    ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final String currency;

  const _OrderCard({required this.order, required this.currency});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.statusColor(order.status).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 20,
              color: AppColors.statusColor(order.status),
            ),
          ),
          title: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.orderNumber,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              StatusChip(status: order.status),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${order.customerName ?? 'عميل'} • ${AppUtils.date(order.createdAt)}',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
          ),
          children: <Widget>[
            const Divider(),
            const SizedBox(height: 8),
            if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
              _infoRow(
                Icons.phone_outlined,
                'جوال العميل',
                order.customerPhone!,
                theme,
              ),
            ...order.items.map(
              (OrderItemModel item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '×${item.quantity}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.electricBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Text(
                      AppUtils.money(item.subtotal, currency: currency),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (order.notes != null && order.notes!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'ملاحظات: ${order.notes}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Text(
                  'الإجمالي',
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  AppUtils.money(order.total, currency: currency),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.electricBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _changeStatus(context, order),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text('تغيير الحالة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.metallicSilverDark),
          const SizedBox(width: 8),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, OrderModel order) async {
    final String? status = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'تغيير حالة الطلب ${order.orderNumber}',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            ...<String>['pending', 'completed', 'cancelled'].map(
              (String status) => ListTile(
                leading: Icon(
                  status == 'completed'
                      ? Icons.check_circle_outline_rounded
                      : status == 'cancelled'
                          ? Icons.cancel_outlined
                          : Icons.hourglass_bottom_rounded,
                  color: AppColors.statusColor(status),
                ),
                title: Text(AppColors.statusLabelAr(status)),
                trailing: order.status == status
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.electricBlue)
                    : null,
                onTap: () => Navigator.of(ctx).pop(status),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (status == null || status == order.status || !context.mounted) return;
    final bool success =
        await context.read<OrdersProvider>().updateStatus(order.id, status);
    if (!context.mounted) return;
    AppUtils.showSnack(
      context,
      success ? 'تم تحديث حالة الطلب' : 'تعذر تحديث الحالة',
      isError: !success,
    );
  }
}
