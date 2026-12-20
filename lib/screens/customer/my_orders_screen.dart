import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/status_chip.dart';

/// طلبات العميل ومتابعة حالتها.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrdersProvider orders = context.watch<OrdersProvider>();
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final String? userId = context.watch<AuthProvider>().userId;

    if (orders.isLoading && orders.myOrders.isEmpty) {
      return const ListSkeleton(count: 4, height: 140);
    }

    if (orders.error != null && orders.myOrders.isEmpty) {
      return ErrorView(
        message: orders.error!,
        onRetry: () {
          if (userId != null) {
            context.read<OrdersProvider>().loadMyOrders(userId);
          }
        },
      );
    }

    if (orders.myOrders.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'لا توجد طلبات بعد',
        subtitle: 'عند إرسال أول طلب ستتمكن من متابعة حالته هنا',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (userId != null) {
          await context.read<OrdersProvider>().loadMyOrders(userId);
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        itemCount: orders.myOrders.length,
        itemBuilder: (BuildContext context, int index) {
          final OrderModel order = orders.myOrders[index];
          return _OrderCard(order: order, currency: currency);
        },
      ),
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
    final Color statusColor = AppColors.statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  statusColor.withOpacity(0.12),
                  statusColor.withOpacity(0.02),
                ],
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        order.orderNumber,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        AppUtils.date(order.createdAt),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: order.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                ...order.items.take(3).map(
                      (OrderItemModel item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: <Widget>[
                            Text(
                              '×${item.quantity}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.electricBlue,
                                fontWeight: FontWeight.w700,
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
                              AppUtils.money(item.subtotal,
                                  currency: currency),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                if (order.items.length > 3)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '+${order.items.length - 3} منتجات أخرى',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.metallicSilverDark,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text(
                      '${order.itemsCount} قطعة',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                    const Spacer(),
                    const Text(
                      'الإجمالي:',
                      style: TextStyle(fontSize: 11),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppUtils.money(order.total, currency: currency),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                if (order.notes != null && order.notes!.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'ملاحظاتك: ${order.notes}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
