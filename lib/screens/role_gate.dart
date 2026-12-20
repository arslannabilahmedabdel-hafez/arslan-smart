import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'admin/admin_shell.dart';
import 'auth/login_screen.dart';
import 'customer/customer_shell.dart';

/// بوابة التوجيه: تختار واجهة المدير أو واجهة العميل حسب دور الحساب.
class RoleGate extends StatelessWidget {
  static const String routeName = '/gate';

  const RoleGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    if (auth.status == AuthStatus.unknown ||
        (auth.isLoggedIn && auth.profile == null)) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    return auth.isAdmin ? const AdminShell() : const CustomerShell();
  }
}
