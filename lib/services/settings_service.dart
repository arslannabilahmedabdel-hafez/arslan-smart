import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_settings_model.dart';
import 'api.dart';

/// قراءة وتحديث إعدادات المتجر (الاسم، الشعار، بيانات التواصل، اللون الأساسي).
class SettingsService {
  SupabaseClient get _client => Api.client;

  static const AppSettingsModel defaults = AppSettingsModel();

  Future<AppSettingsModel> fetchSettings() async {
    final Map<String, dynamic>? data = await _client
        .from('app_settings')
        .select()
        .eq('id', 1)
        .maybeSingle();
    if (data == null) return defaults;
    return AppSettingsModel.fromMap(data);
  }

  Future<void> updateSettings(AppSettingsModel settings) async {
    await _client
        .from('app_settings')
        .upsert(<String, dynamic>{'id': 1, ...settings.toUpdateMap()});
  }
}
