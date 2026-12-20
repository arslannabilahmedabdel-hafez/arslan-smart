import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';
import 'product_form_screen.dart';

/// إدارة الأصناف والمنتجات (إضافة/تعديل/حذف/إخفاء).
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final String currency = context.watch<SettingsProvider>().settings.currency;
    final List<ProductModel> products = catalog.filteredProducts;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: catalog.search,
              decoration: InputDecoration(
                hintText: 'ابحث باسم الصنف أو التصنيف...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          catalog.search('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Text(
                  '${AppUtils.number(products.length)} صنف',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                if (catalog.outOfStockCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${catalog.outOfStockCount} نفدت كميته',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: catalog.isLoading
                ? const ListSkeleton()
                : products.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'لا توجد أصناف',
                        subtitle: _searchController.text.isEmpty
                            ? 'ابدأ بإضافة أول صنف إلى متجرك'
                            : 'لا توجد نتائج مطابقة لبحثك',
                        actionText:
                            _searchController.text.isEmpty ? 'إضافة صنف' : null,
                        onAction: _searchController.text.isEmpty
                            ? () => _openForm(context)
                            : null,
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            context.read<CatalogProvider>().load(showLoader: false),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: products.length,
                          itemBuilder: (BuildContext context, int index) {
                            final ProductModel product = products[index];
                            return _ProductTile(
                              product: product,
                              currency: currency,
                              onEdit: () => _openForm(context, product: product),
                              onDelete: () => _delete(context, product),
                              onToggle: () => _toggle(context, product),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('صنف جديد'),
      ),
    );
  }

  void _openForm(BuildContext context, {ProductModel? product}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );
  }

  Future<void> _delete(BuildContext context, ProductModel product) async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'حذف الصنف',
      message: 'هل تريد حذف «${product.name}» نهائياً؟ لا يمكن التراجع عن هذه العملية.',
      confirmText: 'حذف',
    );
    if (!ok || !context.mounted) return;
    final bool success = await context.read<CatalogProvider>().deleteProduct(product.id);
    if (!context.mounted) return;
    AppUtils.showSnack(
      context,
      success ? 'تم حذف الصنف' : 'تعذر حذف الصنف',
      isError: !success,
    );
  }

  Future<void> _toggle(BuildContext context, ProductModel product) async {
    final bool success = await context.read<CatalogProvider>().toggleProduct(product);
    if (!context.mounted) return;
    AppUtils.showSnack(
      context,
      success
          ? (product.isActive ? 'تم إخفاء الصنف' : 'تم إظهار الصنف')
          : 'تعذر تعديل حالة الصنف',
      isError: !success,
    );
  }
}

class _ProductTile extends StatelessWidget {
  final ProductModel product;
  final String currency;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _ProductTile({
    required this.product,
    required this.currency,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1E2C55) : const Color(0xFFE1E7F3),
        ),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 64,
              height: 64,
              child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (!product.isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'مخفي',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  product.categoryName ?? 'بدون تصنيف',
                  style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Text(
                      AppUtils.money(product.price, currency: currency),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (product.inStock
                                ? AppColors.success
                                : AppColors.danger)
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.inStock ? 'المخزون: ${product.stock}' : 'نفد',
                        style: TextStyle(
                          fontSize: 9,
                          color: product.inStock
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            onSelected: (String value) {
              switch (value) {
                case 'edit':
                  onEdit();
                  break;
                case 'toggle':
                  onToggle();
                  break;
                case 'delete':
                  onDelete();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('تعديل'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'toggle',
                child: Row(
                  children: <Widget>[
                    Icon(
                      product.isActive
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(product.isActive ? 'إخفاء' : 'إظهار'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.delete_outline_rounded,
                        size: 18, color: AppColors.danger),
                    SizedBox(width: 10),
                    Text('حذف', style: TextStyle(color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.darkSurfaceAlt.withOpacity(0.5),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.metallicSilverDark,
        size: 24,
      ),
    );
  }
}
