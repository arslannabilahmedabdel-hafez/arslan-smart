import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

/// إدارة التصنيفات والأقسام.
class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final List<CategoryModel> categories = catalog.categories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: catalog.isLoading
          ? const ListSkeleton(count: 5, height: 74)
          : categories.isEmpty
              ? EmptyState(
                  icon: Icons.category_outlined,
                  title: 'لا توجد تصنيفات',
                  subtitle: 'أضف أقساماً لتنظيم أصناف متجرك',
                  actionText: 'إضافة تصنيف',
                  onAction: () => _openForm(context),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  itemCount: categories.length,
                  itemBuilder: (BuildContext context, int index) {
                    final CategoryModel category = categories[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1E2C55)
                              : const Color(0xFFE1E7F3),
                        ),
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.blueGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              category.name.characters.first,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          category.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${catalog.productsCountInCategory(category.id)} صنف'
                          '${category.description != null && category.description!.isNotEmpty ? ' • ${category.description}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 19),
                              onPressed: () => _openForm(context, category: category),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _delete(context, category),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('تصنيف جديد'),
      ),
    );
  }

  Future<void> _delete(BuildContext context, CategoryModel category) async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'حذف التصنيف',
      message:
          'هل تريد حذف «${category.name}»؟ الأصناف المرتبطة به ستصبح بدون تصنيف.',
      confirmText: 'حذف',
    );
    if (!ok || !context.mounted) return;
    final bool success =
        await context.read<CatalogProvider>().deleteCategory(category.id);
    if (!context.mounted) return;
    AppUtils.showSnack(
      context,
      success ? 'تم حذف التصنيف' : 'تعذر حذف التصنيف',
      isError: !success,
    );
  }

  Future<void> _openForm(BuildContext context, {CategoryModel? category}) async {
    final TextEditingController nameController =
        TextEditingController(text: category?.name ?? '');
    final TextEditingController descController =
        TextEditingController(text: category?.description ?? '');
    final TextEditingController orderController =
        TextEditingController(text: (category?.sortOrder ?? 0).toString());
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    category == null ? 'إضافة تصنيف' : 'تعديل التصنيف',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'اسم التصنيف'),
                    validator: (String? v) =>
                        Validators.requiredField(v, label: 'اسم التصنيف'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'وصف مختصر (اختياري)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: orderController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ترتيب العرض',
                      hintText: '0',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final CatalogProvider provider =
                          ctx.read<CatalogProvider>();
                      final CategoryModel model = CategoryModel(
                        id: category?.id ?? '',
                        name: nameController.text.trim(),
                        description: descController.text.trim().isEmpty
                            ? null
                            : descController.text.trim(),
                        sortOrder: int.tryParse(orderController.text.trim()) ?? 0,
                      );
                      final bool success = category == null
                          ? await provider.addCategory(model)
                          : await provider.updateCategory(model);
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!context.mounted) return;
                      AppUtils.showSnack(
                        context,
                        success
                            ? (category == null
                                ? 'تمت إضافة التصنيف'
                                : 'تم تحديث التصنيف')
                            : 'تعذر حفظ التصنيف',
                        isError: !success,
                      );
                    },
                    child: Text(category == null ? 'إضافة' : 'حفظ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    nameController.dispose();
    descController.dispose();
    orderController.dispose();
  }
}
