import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/app_settings_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/theme_provider.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../auth/login_screen.dart';
import 'admin_customers_screen.dart';

/// إعدادات التطبيق الأساسية (الاسم، الشعار، التواصل، المظهر).
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  String? _logoUrl;
  Uint8List? _pickedBytes;
  String? _pickedName;

  void _fill(AppSettingsModel settings) {
    if (_initialized) return;
    _nameController.text = settings.appName;
    _phoneController.text = settings.phone ?? '';
    _emailController.text = settings.email ?? '';
    _whatsappController.text = settings.whatsapp ?? '';
    _addressController.text = settings.address ?? '';
    _aboutController.text = settings.about ?? '';
    _currencyController.text = settings.currency;
    _colorController.text = settings.primaryColor;
    _logoUrl = settings.logoUrl;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _aboutController.dispose();
    _currencyController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 90,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedBytes = bytes;
        _pickedName = file.name;
      });
    } catch (_) {
      if (!mounted) return;
      AppUtils.showSnack(context, 'تعذر اختيار الشعار', isError: true);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final SettingsProvider provider = context.read<SettingsProvider>();

    try {
      String? logo = _logoUrl;
      if (_pickedBytes != null) {
        logo = await provider.uploadLogo(
          _pickedBytes!,
          _pickedName ?? 'logo.png',
        );
        if (logo == null) throw Exception('upload_failed');
      }

      final AppSettingsModel model = AppSettingsModel(
        appName: _nameController.text.trim(),
        logoUrl: logo,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        address: _addressController.text.trim(),
        about: _aboutController.text.trim(),
        currency: _currencyController.text.trim().isEmpty
            ? 'ر.س'
            : _currencyController.text.trim(),
        primaryColor: _colorController.text.trim().isEmpty
            ? '#2E7BFF'
            : _colorController.text.trim(),
      );

      final bool success = await provider.save(model);
      if (!mounted) return;
      if (success) {
        setState(() => _logoUrl = logo);
        AppUtils.showSnack(context, 'تم حفظ الإعدادات بنجاح');
      } else {
        AppUtils.showSnack(context, provider.error ?? 'تعذر حفظ الإعدادات',
            isError: true);
      }
    } catch (_) {
      if (!mounted) return;
      AppUtils.showSnack(context, 'تعذر رفع الشعار، حاول مجدداً', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    final bool ok = await AppUtils.confirm(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد الخروج من حساب المدير؟',
      confirmText: 'خروج',
    );
    if (!ok || !mounted) return;
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider provider = context.watch<SettingsProvider>();
    final AuthProvider auth = context.watch<AuthProvider>();
    final ThemeProvider themeProvider = context.watch<ThemeProvider>();
    _fill(provider.settings);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: <Widget>[
          _card(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Stack(
                      children: <Widget>[
                        AppLogo(
                          size: 66,
                          networkUrl: _pickedBytes == null ? _logoUrl : null,
                        ),
                        if (_pickedBytes != null)
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(17),
                              child: Image.memory(_pickedBytes!,
                                  fit: BoxFit.cover),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'شعار التطبيق',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'يظهر في شاشة البداية والقوائم',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _pickLogo,
                      icon: const Icon(Icons.upload_rounded,
                          color: AppColors.electricBlue),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('هوية المتجر'),
          _card(
            child: Column(
              children: <Widget>[
                AppTextField(
                  controller: _nameController,
                  label: 'اسم التطبيق / المتجر',
                  icon: Icons.storefront_outlined,
                  validator: (String? v) =>
                      Validators.requiredField(v, label: 'اسم المتجر'),
                ),
                AppTextField(
                  controller: _currencyController,
                  label: 'رمز العملة',
                  hint: 'ر.س',
                  icon: Icons.attach_money_rounded,
                ),
                AppTextField(
                  controller: _colorController,
                  label: 'اللون الأساسي (HEX)',
                  hint: '#2E7BFF',
                  icon: Icons.palette_outlined,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final RegExp hex = RegExp(r'^#?[0-9a-fA-F]{6}$');
                    if (!hex.hasMatch(v.trim())) {
                      return 'أدخل لوناً بصيغة #RRGGBB';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('معلومات التواصل'),
          _card(
            child: Column(
              children: <Widget>[
                AppTextField(
                  controller: _phoneController,
                  label: 'رقم الهاتف',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                AppTextField(
                  controller: _whatsappController,
                  label: 'واتساب',
                  icon: Icons.chat_bubble_outline_rounded,
                  keyboardType: TextInputType.phone,
                ),
                AppTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                AppTextField(
                  controller: _addressController,
                  label: 'العنوان',
                  icon: Icons.location_on_outlined,
                ),
                AppTextField(
                  controller: _aboutController,
                  label: 'نبذة عن المتجر',
                  icon: Icons.info_outline_rounded,
                  maxLines: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('المظهر والتفضيلات'),
          _card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  value: themeProvider.isDark,
                  onChanged: (bool value) => themeProvider.setDark(value),
                  title: const Text('الوضع الداكن'),
                  subtitle: const Text(
                    'الافتراضي هو الوضع الداكن الأنيق',
                    style: TextStyle(fontSize: 10),
                  ),
                  activeColor: AppColors.electricBlue,
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.people_alt_outlined,
                      color: AppColors.electricBlue),
                  title: const Text('قائمة العملاء'),
                  subtitle: Text(
                    '${context.watch<OrdersProvider>().allOrders.map((dynamic o) => o.customerId).toSet().length} عميل مسجل',
                    style: const TextStyle(fontSize: 10),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminCustomersScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.verified_user_outlined,
                      color: AppColors.success),
                  title: const Text('حساب المدير'),
                  subtitle: Text(
                    auth.email ?? '—',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(_saving ? 'جارٍ الحفظ...' : 'حفظ الإعدادات'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: AppColors.danger),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.danger),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'ARSLAN SMART • الإصدار 1.0.0',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 10, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      child: child,
    );
  }
}
