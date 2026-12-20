import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cart_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';

/// سلة المشتريات وإرسال الطلب.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    final CartProvider cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    final bool ok = await AppUtils.confirm(
      context,
      title: 'تأكيد الطلب',
      message:
          'سيتم إرسال طلب بقيمة ${AppUtils.money(cart.totalPrice, currency: context.read<SettingsProvider>().settings.currency)}. هل تريد المتابعة؟',
      confirmText: 'إرسال الطلب',
      isDanger: false,
    );
    if (!ok || !mounted) return;

    setState(() => _sending = true);
    final OrdersProvider orders = context.read<OrdersProvider>();
    final String? orderNumber = await orders.submitOrder(
      items: cart.toOrderPayload(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _sending = false);

    if (orderNumber != null) {
      cart.clear();
      _notesController.clear();
      final String? userId = context.read<AuthProvider>().userId;
      if (userId != null) {
        await orders.loadMyOrders(userId);
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext ctx) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 54,
          ),
          title: const Text('تم إرسال طلبك بنجاح'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'رقم الطلب',
                style: TextStyle(fontSize: 11),
              ),
              const SizedBox(height: 6),
              Text(
                orderNumber,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.electricBlue,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'يمكنك متابعة حالة الطلب من صفحة «طلباتي».',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('حسناً'),
            ),
          ],
        ),
      );
    } else {
      AppUtils.showSnack(
        context,
        orders.error ?? 'تعذر إرسال الطلب',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final ThemeData theme = Theme.of(context);

    if (cart.isEmpty) {
      return const EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'سلة المشتريات فارغة',
        subtitle: 'أضف بعض المنتجات لتبدأ التسوق',
      );
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            itemCount: cart.items.length,
            itemBuilder: (BuildContext context, int index) {
              final CartItem item = cart.items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF1E2C55)
                        : const Color(0xFFE1E7F3),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: (item.product.imageUrl != null &&
                                item.product.imageUrl!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: item.product.imageUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => _placeholder(),
                              )
                            : _placeholder(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppUtils.money(item.product.price,
                                currency: currency),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.electricBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              QuantityStepper(
                                quantity: item.quantity,
                                max: item.product.stock,
                                size: 28,
                                onIncrement: () =>
                                    cart.increment(item.product.id),
                                onDecrement: () =>
                                    cart.decrement(item.product.id),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => _remove(item),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 20,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'ملاحظات على الطلب (اختياري)',
                    prefixIcon: Icon(Icons.edit_note_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Text(
                      '${cart.totalQuantity} منتج',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    const Text(
                      'الإجمالي:',
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppUtils.money(cart.totalPrice, currency: currency),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.electricBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  text: 'إرسال الطلب',
                  icon: Icons.send_rounded,
                  isLoading: _sending,
                  onPressed: _submitOrder,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _remove(CartItem item) async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'حذف من السلة',
      message: 'هل تريد إزالة «${item.product.name}» من السلة؟',
      confirmText: 'إزالة',
    );
    if (!ok || !mounted) return;
    context.read<CartProvider>().remove(item.product.id);
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.darkSurfaceAlt.withOpacity(0.5),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.metallicSilverDark,
        size: 26,
      ),
    );
  }
}
