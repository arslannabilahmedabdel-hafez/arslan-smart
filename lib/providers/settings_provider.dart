import 'package:flutter/foundation.dart';

import '../models/app_settings_model.dart';
import '../services/api.dart';
import '../services/catalog_service.dart';
import '../services/settings_service.dart';

/// إعدادات المتجر القابلة للتعديل من لوحة المدير.
class SettingsProvider extends ChangeNotifier {
  final SettingsService _service = SettingsService();
  final CatalogService _catalogService = CatalogService();

  AppSettingsModel _settings = SettingsService.defaults;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  AppSettingsModel get settings => _settings;
  bool get isLoading => _loading;
  bool get isSaving => _saving;
  String? get error => _error;

  String get appName => _settings.appName;
  String get currency => _settings.currency;

  Future<void> load() async {
    if (!Api.isReady) return;
    _loading = true;
    notifyListeners();
    try {
      _settings = await _service.fetchSettings();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> save(AppSettingsModel settings) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await _service.updateSettings(settings);
      _settings = settings;
      return true;
    } catch (e) {
      _error = 'تعذر حفظ الإعدادات: ${e.toString().replaceFirst('Exception: ', '')}';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<String?> uploadLogo(Uint8List bytes, String fileName) async {
    try {
      return await _catalogService.uploadLogo(bytes, fileName);
    } catch (e) {
      _error = 'تعذر رفع الشعار';
      notifyListeners();
      return null;
    }
  }
}
