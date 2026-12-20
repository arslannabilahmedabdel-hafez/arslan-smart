import 'package:flutter/material.dart';

/// نظام الألوان الرسمي لتطبيق ARSLAN SMART
/// مستوحى من الشعار: كحلي داكن + أزرق كهربائي + فضي معدني + أبيض نقي.
class AppColors {
  AppColors._();

  // ── الوضع الداكن (الافتراضي) ──────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF050B1E);
  static const Color darkSurface = Color(0xFF0B1533);
  static const Color darkSurfaceAlt = Color(0xFF111E45);
  static const Color darkCard = Color(0xFF0E1836);

  // ── الوضع الفاتح ─────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFE9EEF9);
  static const Color lightCard = Color(0xFFFFFFFF);

  // ── ألوان الهوية (مشتركة) ────────────────────────────────────────────────
  static const Color electricBlue = Color(0xFF2E7BFF);
  static const Color electricBlueDark = Color(0xFF1B5BD6);
  static const Color electricBlueLight = Color(0xFF63A2FF);
  static const Color royalBlue = Color(0xFF1E4FD8);

  static const Color metallicSilver = Color(0xFFC7D0E0);
  static const Color metallicSilverDark = Color(0xFF8C99B0);

  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color textPrimaryDark = Color(0xFFF5F8FF);
  static const Color textSecondaryDark = Color(0xFF9FB0CC);
  static const Color textPrimaryLight = Color(0xFF0A1226);
  static const Color textSecondaryLight = Color(0xFF5A6A85);

  // ── حالات ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF18C07A);
  static const Color warning = Color(0xFFF5A623);
  static const Color danger = Color(0xFFE5484D);
  static const Color info = Color(0xFF2E7BFF);

  static const Color pending = Color(0xFFF5A623);
  static const Color completed = Color(0xFF18C07A);
  static const Color cancelled = Color(0xFFE5484D);

  // ── تدرجات ───────────────────────────────────────────────────────────────
  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: <Color>[electricBlueLight, royalBlue],
  );

  static const LinearGradient silverGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[pureWhite, metallicSilver, metallicSilverDark],
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF101C42), Color(0xFF0A1128)],
  );

  // ── أدوات مساعدة ─────────────────────────────────────────────────────────
  static Color statusColor(String status) {
    switch (status) {
      case 'completed':
        return completed;
      case 'cancelled':
        return cancelled;
      default:
        return pending;
    }
  }

  static String statusLabelAr(String status) {
    switch (status) {
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return 'قيد الانتظار';
    }
  }

  /// تحويل لون hex نصي (#RRGGBB) إلى Color.
  static Color fromHex(String? hex, {Color fallback = electricBlue}) {
    if (hex == null) return fallback;
    String value = hex.trim().replaceAll('#', '');
    if (value.length == 6) value = 'FF$value';
    final int? parsed = int.tryParse(value, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }
}
