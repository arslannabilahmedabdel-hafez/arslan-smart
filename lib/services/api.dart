import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// نقطة وصول موحّدة لعميل Supabase مع حماية من الاستخدام قبل التهيئة.
class Api {
  Api._();

  static SupabaseClient get client => Supabase.instance.client;

  static bool get isReady => SupabaseConfig.isConfigured;

  static User? get currentUser =>
      isReady ? client.auth.currentUser : null;

  static String? get currentUserId => currentUser?.id;
}
