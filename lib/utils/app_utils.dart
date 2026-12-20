import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// أدوات مساعدة عامة: تنسيق الأرقام والتواريخ، والتحقق من المدخلات، والتنبيهات.
class AppUtils {
  AppUtils._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'ar', symbol: '', decimalDigits: 2);

  static String money(double value, {String currency = 'ر.س'}) {
    final String formatted = _currency.format(value).trim();
    return '$formatted $currency';
  }

  static String number(num value) => NumberFormat.decimalPattern('ar').format(value);

  static String date(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('yyyy/MM/dd - hh:mm a', 'ar').format(value);
  }

  static String shortDate(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('yyyy/MM/dd', 'ar').format(value);
  }

  static String timeAgo(DateTime? value) {
    if (value == null) return '—';
    final Duration diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 30) return 'منذ ${diff.inDays} يوم';
    return shortDate(value);
  }

  static void showSnack(BuildContext context, String message,
      {bool isError = false}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: isError ? const Color(0xFFB3261E) : null,
          duration: Duration(seconds: isError ? 4 : 2),
        ),
      );
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    bool isDanger = true,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor:
                  isDanger ? const Color(0xFFE5484D) : const Color(0xFF2E7BFF),
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// التحقق من صحة المدخلات.
class Validators {
  Validators._();

  static String? requiredField(String? value, {String label = 'هذا الحقل'}) {
    if (value == null || value.trim().isEmpty) return '$label مطلوب';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final RegExp regex = RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'صيغة البريد الإلكتروني غير صحيحة';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 6) return 'كلمة المرور يجب أن تكون ٦ أحرف على الأقل';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'تأكيد كلمة المرور مطلوب';
    if (value != original) return 'كلمتا المرور غير متطابقتين';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'رقم الجوال مطلوب';
    if (value.trim().length < 9) return 'رقم الجوال غير صحيح';
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'السعر مطلوب';
    final double? parsed = double.tryParse(value.trim());
    if (parsed == null) return 'أدخل رقماً صحيحاً';
    if (parsed < 0) return 'السعر لا يمكن أن يكون سالباً';
    return null;
  }

  static String? stock(String? value) {
    if (value == null || value.trim().isEmpty) return 'الكمية مطلوبة';
    final int? parsed = int.tryParse(value.trim());
    if (parsed == null) return 'أدخل عدداً صحيحاً';
    if (parsed < 0) return 'الكمية لا يمكن أن تكون سالبة';
    return null;
  }
}
