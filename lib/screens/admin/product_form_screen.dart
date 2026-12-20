import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

/// نموذج إضافة/تعديل صنف مع رفع صورة.
class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  String? _categoryId;
  String? _imageUrl;
  bool _isActive = true;
  bool _saving = false;
  bool _uploading = false;
  Uint8List? _pickedBytes;
  String? _pickedName;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final ProductModel? product = widget.product;
    if (product != null) {
      _nameController.text = product.name;
      _descriptionController.text = product.description ?? '';
      _priceController.text = product.price.toString();
      _stockController.text = product.stock.toString();
      _categoryId = product.categoryId;
      _imageUrl = product.imageUrl;
      _isActive = product.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1400,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() => _uploading = true);
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedBytes = bytes;
        _pickedName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      AppUtils.showSnack(context, 'تعذر اختيار الصورة', isError: true);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_categoryId == null) {
      AppUtils.showSnack(context, 'يرجى اختيار التصنيف', isError: true);
      return;
    }

    setState(() => _saving = true);
    final CatalogProvider catalog = context.read<CatalogProvider>();

    try {
      String? finalImage = _imageUrl;
      if (_pickedBytes != null) {
        setState(() => _uploading = true);
        finalImage = await catalog.uploadImage(
          _pickedBytes!,
          _pickedName ?? 'product.jpg',
        );
        if (finalImage == null) {
          throw Exception('upload_failed');
        }
      }

      final ProductModel model = ProductModel(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        categoryId: _categoryId,
        stock: int.parse(_stockController.text.trim()),
        imageUrl: finalImage,
        isActive: _isActive,
      );

      final bool success = _isEditing
          ? await catalog.updateProduct(model)
          : await catalog.addProduct(model);

      if (!mounted) return;
      if (success) {
        AppUtils.showSnack(
          context,
          _isEditing ? 'تم تحديث الصنف بنجاح' : 'تمت إضافة الصنف بنجاح',
        );
        Navigator.of(context).pop();
      } else {
        AppUtils.showSnack(context, catalog.error ?? 'تعذر حفظ الصنف',
            isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      AppUtils.showSnack(
        context,
        'تعذر رفع الصورة، تحقق من إعدادات التخزين.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _uploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<CategoryModel> categories =
        context.watch<CatalogProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل الصنف' : 'إضافة صنف جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: <Widget>[
            _imagePicker(),
            const SizedBox(height: 18),
            AppTextField(
              controller: _nameController,
              label: 'اسم الصنف',
              icon: Icons.inventory_2_outlined,
              validator: (String? v) =>
                  Validators.requiredField(v, label: 'اسم الصنف'),
            ),
            AppTextField(
              controller: _descriptionController,
              label: 'الوصف',
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    controller: _priceController,
                    label: 'السعر',
                    icon: Icons.payments_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: Validators.price,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _stockController,
                    label: 'الكمية',
                    icon: Icons.numbers_rounded,
                    keyboardType: TextInputType.number,
                    validator: Validators.stock,
                  ),
                ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                prefixIcon: Icon(Icons.category_outlined, size: 20),
              ),
              items: categories
                  .map(
                    (CategoryModel c) => DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF1E2C55)
                      : const Color(0xFFE1E7F3),
                ),
              ),
              child: SwitchListTile(
                value: _isActive,
                onChanged: (bool value) => setState(() => _isActive = value),
                title: const Text('إظهار الصنف في المتجر'),
                subtitle: const Text(
                  'عند الإخفاء يبقى الصنف محفوظاً لكنه لا يظهر للعملاء',
                  style: TextStyle(fontSize: 10),
                ),
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.electricBlue,
              ),
            ),
            const SizedBox(height: 26),
            PrimaryButton(
              text: _isEditing ? 'حفظ التعديلات' : 'إضافة الصنف',
              icon: Icons.save_rounded,
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePicker() {
    final bool hasImage =
        _pickedBytes != null || (_imageUrl != null && _imageUrl!.isNotEmpty);

    return GestureDetector(
      onTap: _uploading ? null : () => _showSourceSheet(),
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          color: AppColors.electricBlue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.electricBlue.withOpacity(0.35),
            width: 1.4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (_pickedBytes != null)
              Image.memory(_pickedBytes!, fit: BoxFit.cover)
            else if (hasImage)
              CachedNetworkImage(imageUrl: _imageUrl!, fit: BoxFit.cover)
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 44,
                    color: AppColors.electricBlue,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'اختر صورة الصنف',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            if (_uploading)
              Container(
                color: Colors.black.withOpacity(0.45),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            if (hasImage && !_uploading)
              Positioned(
                top: 8,
                left: 8,
                child: Row(
                  children: <Widget>[
                    _circleAction(
                      icon: Icons.photo_camera_rounded,
                      onTap: () => _showSourceSheet(),
                    ),
                    const SizedBox(width: 8),
                    _circleAction(
                      icon: Icons.delete_outline_rounded,
                      onTap: () => setState(() {
                        _pickedBytes = null;
                        _imageUrl = null;
                      }),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _circleAction({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: Colors.white),
      ),
    );
  }

  void _showSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.electricBlue),
              title: const Text('المعرض'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: AppColors.electricBlue),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
