import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/product_card.dart';
import 'product_details_screen.dart';

/// الصفحة الرئيسية للعميل: بحث + فلترة + شبكة المنتجات.
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenCart;

  const HomeScreen({super.key, required this.onOpenCart});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final String name = context.watch<AuthProvider>().profile?.displayName ?? '';

    final List<ProductModel> products = catalog.filteredProducts
        .where((ProductModel p) => p.isActive)
        .toList();

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<CatalogProvider>().load(showLoader: false);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _greeting(name),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (String value) {
                      catalog.search(value);
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'ابحث عن منتج...',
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
                  const SizedBox(height: 16),
                  _categoriesRow(catalog),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          if (catalog.isLoading)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 460,
                child: ProductGridSkeleton(),
              ),
            )
          else if (catalog.error != null && products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: catalog.error!,
                onRetry: () => context.read<CatalogProvider>().load(),
              ),
            )
          else if (products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'لا توجد منتجات مطابقة',
                subtitle: 'جرّب كلمة بحث أخرى أو اختر تصنيفاً مختلفاً',
                actionText: 'إعادة تعيين الفلاتر',
                onAction: () {
                  _searchController.clear();
                  catalog.clearFilters();
                  setState(() {});
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 700 ? 3 : 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.66,
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    final ProductModel product = products[index];
                    return ProductCard(
                      product: product,
                      currency: currency,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductDetailsScreen(product: product),
                        ),
                      ),
                      onAddToCart: () {
                        context.read<CartProvider>().add(product);
                        AppUtils.showSnack(context, 'تمت الإضافة إلى السلة');
                      },
                    );
                  },
                  childCount: products.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _greeting(String name) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.darkCardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.electricBlue.withOpacity(0.25)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name.isEmpty ? 'أهلاً بك 👋' : 'أهلاً $name 👋',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'اكتشف أحدث المنتجات والعروض الحصرية',
                  style: TextStyle(
                    color: AppColors.metallicSilver,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.electricBlue.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.electricBlueLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoriesRow(CatalogProvider catalog) {
    final List<CategoryModel> categories = catalog.categories;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final bool isAll = index == 0;
          final CategoryModel? category =
              isAll ? null : categories[index - 1];
          final bool selected = isAll
              ? catalog.selectedCategoryId == null
              : catalog.selectedCategoryId == category!.id;

          return GestureDetector(
            onTap: () => catalog.filterByCategory(isAll ? null : category!.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.blueGradient : null,
                color: selected ? null : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : AppColors.metallicSilverDark.withOpacity(0.28),
                ),
              ),
              child: Text(
                isAll ? 'الكل' : category!.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
