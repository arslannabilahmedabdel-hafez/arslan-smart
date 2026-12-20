import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';

/// تفاصيل المنتج مع إضافة للسلة.
class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final ProductModel product = widget.product;
    final ThemeData theme = Theme.of(context);
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 330,
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.35),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: (product.imageUrl != null &&
                      product.imageUrl!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.darkSurfaceAlt,
                      ),
                      errorWidget: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (product.categoryName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.categoryName!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.electricBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Text(
                        AppUtils.money(product.price, currency: currency),
                        style: const TextStyle(
                          color: AppColors.electricBlue,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: (product.inStock
                                  ? AppColors.success
                                  : AppColors.danger)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.inStock
                              ? 'متوفر (${product.stock})'
                              : 'نفدت الكمية',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: product.inStock
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(height: 1, color: isDark
                      ? const Color(0xFF1E2C55)
                      : const Color(0xFFE1E7F3)),
                  const SizedBox(height: 18),
                  Text(
                    'وصف المنتج',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (product.description != null &&
                            product.description!.trim().isNotEmpty)
                        ? product.description!
                        : 'لا يوجد وصف متاح لهذا المنتج.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.9,
                      color: isDark
                          ? AppColors.metallicSilver
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: <Widget>[
                      Text(
                        'الكمية',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      QuantityStepper(
                        quantity: _quantity,
                        max: product.stock,
                        onIncrement: () {
                          if (_quantity >= product.stock) return;
                          setState(() => _quantity++);
                        },
                        onDecrement: () {
                          if (_quantity <= 1) return;
                          setState(() => _quantity--);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'الإجمالي',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.metallicSilverDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppUtils.money(product.price * _quantity,
                                  currency: currency),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.electricBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 190,
                        child: PrimaryButton(
                          text: 'أضف إلى السلة',
                          icon: Icons.add_shopping_cart_rounded,
                          onPressed: product.inStock
                              ? () {
                                  context
                                      .read<CartProvider>()
                                      .add(product, quantity: _quantity);
                                  AppUtils.showSnack(
                                      context, 'تمت الإضافة إلى السلة');
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.darkSurfaceAlt.withOpacity(0.6),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 80,
        color: AppColors.metallicSilverDark,
      ),
    );
  }
}
