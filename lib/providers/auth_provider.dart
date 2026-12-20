import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../services/api.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, unauthenticated, authenticating, authenticated }

/// إدارة جلسة المستخدم ودوره (مدير/عميل).
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    if (Api.isReady) {
      _session = Api.client.auth.currentSession;
      if (_session != null) {
        _status = AuthStatus.authenticated;
        _loadProfile();
      } else {
        _status = AuthStatus.unauthenticated;
      }
      _authSubscription =
          _authService.authStateChanges.listen(_onAuthStateChanged);
    } else {
      _status = AuthStatus.unauthenticated;
    }
  }

  final AuthService _authService = AuthService();

  StreamSubscription<AuthState>? _authSubscription;
  Session? _session;
  UserProfile? _profile;
  AuthStatus _status = AuthStatus.unknown;
  String? _error;

  AuthStatus get status => _status;
  UserProfile? get profile => _profile;
  bool get isLoggedIn => _session != null;
  bool get isAdmin => _profile?.isAdmin ?? false;
  bool get isLoading => _status == AuthStatus.authenticating;
  String? get error => _error;
  String? get userId => _session?.user.id;
  String? get email => _session?.user.email;

  void _onAuthStateChanged(AuthState state) {
    _session = state.session;
    if (state.session == null) {
      _profile = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    } else {
      _status = AuthStatus.authenticated;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    final String? id = _session?.user.id;
    if (id == null) return;
    try {
      _profile = await _authService.fetchProfile(id);
    } catch (_) {
      _profile = null;
    }
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    _status = AuthStatus.authenticating;
    _error = null;
    notifyListeners();
    try {
      _profile = await _authService.signIn(email: email, password: password);
      _session = _authService.currentSession;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = AuthService.arabicError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? address,
  }) async {
    _status = AuthStatus.authenticating;
    _error = null;
    notifyListeners();
    try {
      _profile = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        address: address,
      );
      _session = _authService.currentSession;
      _status = _session != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = AuthService.arabicError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) async {
    final String? id = _session?.user.id;
    if (id == null) return false;
    try {
      await _authService.updateProfile(
        userId: id,
        fullName: fullName,
        phone: phone,
        address: address,
      );
      _profile = _profile?.copyWith(
            fullName: fullName.trim(),
            phone: phone?.trim(),
            address: address?.trim(),
          ) ??
          UserProfile(
            id: id,
            fullName: fullName.trim(),
            phone: phone,
            address: address,
            role: UserRole.customer,
          );
      notifyListeners();
      return true;
    } catch (e) {
      _error = AuthService.arabicError(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() => _loadProfile();

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _authService.sendPasswordReset(email);
      return null;
    } catch (e) {
      return AuthService.arabicError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (_) {}
    _profile = null;
    _session = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
