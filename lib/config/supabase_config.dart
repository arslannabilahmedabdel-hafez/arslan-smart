/// إعدادات الاتصال بمشروع Supabase.
///
/// الطريقة الآمنة (الافتراضية): لا تكتب المفاتيح هنا، بل شغّل التطبيق بالأمر:
///   flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
///
/// أو عدّل القيم الافتراضية أدناه مباشرة أثناء التطوير.
class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://pzkxjjtshbkgfoydgxpb.supabase.co',
  );

  /// مفتاح anon public فقط — لا تضع مفتاح service_role هنا أبداً.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_avb3vjqJx9_kYCP4dEvjkQ_2QQMmn-m',
  );print('');

  /// اسم حاوية الصور في Supabase Storage.
  static const String productBucket = 'product-images';

  /// هل تم ضبط الإعدادات؟ إن لم تُضبط تظهر شاشة إرشادية بدل التطبيق.
  static bool get isConfigured {
    final bool urlOk = supabaseUrl.startsWith('https://') &&
        !supabaseUrl.contains('YOUR-PROJECT-REF');
    final bool keyOk =
        supabaseAnonKey.length > 40 && !supabaseAnonKey.startsWith('YOUR-');
    return urlOk && keyOk;
  }
}
