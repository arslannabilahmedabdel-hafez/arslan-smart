import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../models/user_profile.dart';
import '../../providers/orders_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

/// قائمة العملاء المسجلين مع عدد طلبات كل عميل.
class AdminCustomersScreen extends StatelessWidget {
  const AdminCustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrdersProvider orders = context.watch<OrdersProvider>();
    final Set<String> customersIds = orders.allOrders
        .map((OrderModel o) => o.customerId)
        .toSet();

    final Map<String, UserProfile> customers = <String, UserProfile>{};
    for (final OrderModel order in orders.allOrders) {
      if (!customers.containsKey(order.customerId)) {
        customers[order.customerId] = UserProfile(
          id: order.customerId,
          fullName: order.customerName ?? 'عميل',
          phone: order.customerPhone,
        );
      }
    }

    final List<UserProfile> list = customers.values.toList()
      ..sort((UserProfile a, UserProfile b) =>
          a.displayName.compareTo(b.displayName));

    return Scaffold(
      appBar: AppBar(title: const Text('العملاء المسجلون')),
      body: orders.isLoading
          ? const ListSkeleton(count: 6, height: 76)
          : list.isEmpty
              ? const EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'لا يوجد عملاء بعد',
                  subtitle: 'سيظهر هنا كل عميل قام بتسجيل طلب',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (BuildContext context, int index) {
                    final UserProfile customer = list[index];
                    final List<OrderModel> customerOrders = orders.allOrders
                        .where((OrderModel o) => o.customerId == customer.id)
                        .toList();
                    final double total = customerOrders.fold<double>(
                      0,
                      (double sum, OrderModel o) =>
                          o.status == 'cancelled' ? sum : sum + o.total,
                    );

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1E2C55)
                              : const Color(0xFFE1E7F3),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 23,
                            backgroundColor:
                                AppColors.electricBlue.withOpacity(0.15),
                            child: Text(
                              customer.initials,
                              style: const TextStyle(
                                color: AppColors.electricBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  customer.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  customer.phone?.isNotEmpty == true
                                      ? customer.phone!
                                      : 'لا يوجد رقم جوال',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.metallicSilverDark,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${customerOrders.length} طلب • '
                                  '${AppUtils.money(total)}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.electricBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              customersIds.contains(customer.id)
                                  ? 'نشط'
                                  : 'جديد',
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
