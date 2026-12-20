import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import 'api.dart';

/// خدمة المصادقة: تسجيل الدخول، إنشاء الحساب، الخروج، وجلب الملف الشخصي.
class AuthService {
  SupabaseClient get _client => Api.client;

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserProfile?> fetchProfile(String userId) async {
    final Map<String, dynamic>? data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return UserProfile.fromMap(data);
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final User? user = response.user;
    if (user == null) {
      throw const AuthException('تعذر تسجيل الدخول، تحقق من البيانات.');
    }
    final UserProfile? profile = await fetchProfile(user.id);
    if (profile == null) {
      throw const AuthException('لم يتم العثور على ملف المستخدم.');
    }
    return profile;
  }

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? address,
  }) async {
    final AuthResponse response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{
        'full_name': fullName.trim(),
        'phone': phone?.trim(),
        'address': address?.trim(),
      },
    );

    final User? user = response.user;
    if (user == null) {
      throw const AuthException('تعذر إنشاء الحساب، حاول مرة أخرى.');
    }

    // في حال كان تأكيد البريد الإلكتروني مفعّلاً لا توجد جلسة بعد التسجيل.
    if (response.session == null) {
      throw const AuthException(
        'تم إنشاء الحساب. يرجى تأكيد بريدك الإلكتروني ثم تسجيل الدخول.',
      );
    }

    final UserProfile? profile = await fetchProfile(user.id);
    return profile ??
        UserProfile(
          id: user.id,
          fullName: fullName.trim(),
          phone: phone?.trim(),
          address: address?.trim(),
          role: UserRole.customer,
        );
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    String? phone,
    String? address,
  }) async {
    await _client.from('profiles').update(<String, dynamic>{
      'full_name': fullName.trim(),
      'phone': phone?.trim(),
      'address': address?.trim(),
    }).eq('id', userId);
  }

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// تحويل رسائل الأخطاء إلى نصوص عربية مفهومة للمستخدم.
  static String arabicError(Object error) {
    if (error is AuthException) {
      final String msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      }
      if (msg.contains('email not confirmed')) {
        return 'لم يتم تأكيد البريد الإلكتروني بعد. راجع صندوق الوارد.';
      }
      if (msg.contains('user already registered')) {
        return 'هذا البريد الإلكتروني مسجّل مسبقاً.';
      }
      if (msg.contains('password should be at least')) {
        return 'كلمة المرور قصيرة جداً (٦ أحرف على الأقل).';
      }
      if (msg.contains('unable to validate email') ||
          msg.contains('invalid format')) {
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      }
      if (msg.contains('network') || msg.contains('socket')) {
        return 'تعذر الاتصال بالخادم. تحقق من اتصالك بالإنترنت.';
      }
      return error.message;
    }
    if (error is PostgrestException) {
      return 'خطأ في قاعدة البيانات: ${error.message}';
    }
    final String text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مجدداً.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}
