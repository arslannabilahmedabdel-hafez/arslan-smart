import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/orders_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/theme_provider.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_text_field.dart';

/// حساب العميل: تعديل البيانات، المظهر، التواصل، الخروج.
class ProfileScreen extends StatelessWidget {
  final Future<void> Function() onLogout;

  const ProfileScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AuthProvider auth = context.watch<AuthProvider>();
    final UserProfile? profile = auth.profile;
    final ThemeProvider themeProvider = context.watch<ThemeProvider>();
    final String appName = context.watch<SettingsProvider>().settings.appName;
    final int ordersCount = context.watch<OrdersProvider>().myOrders.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.darkCardGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.electricBlue.withOpacity(0.28),
            ),
          ),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.electricBlue.withOpacity(0.18),
                child: Text(
                  profile?.initials ?? 'A',
                  style: const TextStyle(
                    color: AppColors.electricBlueLight,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile?.displayName ?? 'عميل',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.metallicSilver,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'عميل',
                        style: TextStyle(
                          fontSize: 9,
                          color: AppColors.electricBlueLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: _statCard(
                context,
                icon: Icons.receipt_long_rounded,
                value: '$ordersCount',
                label: 'طلباتي',
                color: AppColors.electricBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                context,
                icon: Icons.local_shipping_outlined,
                value:
                    '${context.watch<OrdersProvider>().myOrders.where((dynamic o) => o.status == 'pending').length}',
                label: 'قيد التنفيذ',
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                context,
                icon: Icons.check_circle_outline_rounded,
                value:
                    '${context.watch<OrdersProvider>().myOrders.where((dynamic o) => o.status == 'completed').length}',
                label: 'مكتملة',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _tile(
          context,
          icon: Icons.edit_outlined,
          title: 'تعديل بياناتي',
          subtitle: 'الاسم، الجوال، العنوان',
          onTap: () => _showEditSheet(context, auth),
        ),
        _tile(
          context,
          icon: themeProvider.isDark
              ? Icons.dark_mode_rounded
              : Icons.light_mode_rounded,
          title: 'الوضع الليلي',
          subtitle: themeProvider.isDark ? 'مفعّل' : 'معطّل',
          trailing: Switch(
            value: themeProvider.isDark,
            activeColor: AppColors.electricBlue,
            onChanged: themeProvider.setDark,
          ),
          onTap: () => themeProvider.toggle(),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('تواصل معنا', style: theme.textTheme.titleSmall),
        ),
        const SizedBox(height: 8),
        _contactCard(context),
        const SizedBox(height: 16),
        _tile(
          context,
          icon: Icons.info_outline_rounded,
          title: 'عن التطبيق',
          subtitle: '$appName • الإصدار 1.0.0',
          onTap: () => _showAbout(context, appName),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
          label: const Text(
            'تسجيل الخروج',
            style: TextStyle(color: AppColors.danger),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.danger),
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.electricBlue.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: AppColors.electricBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, style: const TextStyle(fontSize: 10)),
        trailing: trailing ?? const Icon(Icons.chevron_left_rounded, size: 20),
      ),
    );
  }

  Widget _contactCard(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E2C55)
              : const Color(0xFFE1E7F3),
        ),
      ),
      child: Column(
        children: <Widget>[
          _contactRow(Icons.phone_outlined, 'الهاتف', settings.phone),
          _contactRow(Icons.chat_bubble_outline_rounded, 'واتساب', settings.whatsapp),
          _contactRow(Icons.alternate_email_rounded, 'البريد', settings.email),
          _contactRow(Icons.location_on_outlined, 'العنوان', settings.address),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.metallicSilverDark),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 11)),
          const Spacer(),
          Text(
            (value == null || value.trim().isEmpty) ? '—' : value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditSheet(BuildContext context, AuthProvider auth) async {
    final UserProfile? profile = auth.profile;
    final TextEditingController nameController =
        TextEditingController(text: profile?.fullName ?? '');
    final TextEditingController phoneController =
        TextEditingController(text: profile?.phone ?? '');
    final TextEditingController addressController =
        TextEditingController(text: profile?.address ?? '');
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('تعديل بياناتي',
                      style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: nameController,
                    label: 'الاسم الكامل',
                    icon: Icons.person_outline_rounded,
                    validator: (String? v) =>
                        Validators.requiredField(v, label: 'الاسم'),
                  ),
                  AppTextField(
                    controller: phoneController,
                    label: 'رقم الجوال',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  AppTextField(
                    controller: addressController,
                    label: 'العنوان',
                    icon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final bool ok = await auth.updateProfile(
                        fullName: nameController.text,
                        phone: phoneController.text,
                        address: addressController.text,
                      );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!context.mounted) return;
                      AppUtils.showSnack(
                        context,
                        ok ? 'تم تحديث البيانات' : 'تعذر تحديث البيانات',
                        isError: !ok,
                      );
                    },
                    child: const Text('حفظ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
  }

  Future<void> _showAbout(BuildContext context, String appName) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        icon: const Icon(Icons.storefront_rounded,
            color: AppColors.electricBlue, size: 40),
        title: Text(appName),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'تطبيق متجر إلكتروني متكامل يتيح لك تصفح المنتجات وإرسال الطلبات '
              'ومتابعة حالتها بكل سهولة.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.8),
            ),
            SizedBox(height: 12),
            Text(
              'الإصدار 1.0.0',
              style: TextStyle(fontSize: 10, color: AppColors.metallicSilverDark),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}
