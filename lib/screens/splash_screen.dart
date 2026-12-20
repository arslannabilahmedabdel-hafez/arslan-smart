import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import 'admin/admin_shell.dart';
import 'auth/login_screen.dart';
import 'customer/customer_shell.dart';

/// شاشة البداية (Splash) مع تحميل مسبق للبيانات وتوجيه حسب الدور.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    final AuthProvider auth = context.read<AuthProvider>();
    if (auth.isLoggedIn) {
      // تحميل مسبق للبيانات لتسريع الواجهة.
      await Future.wait<void>(<Future<void>>[
        context.read<SettingsProvider>().load(),
        context.read<CatalogProvider>().load(showLoader: false),
      ]);
      if (!mounted) return;
      if (auth.isAdmin) {
        await context.read<OrdersProvider>().loadAllOrders();
      } else if (auth.userId != null) {
        await context.read<OrdersProvider>().loadMyOrders(auth.userId!);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const _RouteDecider(),
        transitionsBuilder: (_, Animation<double> animation, __, Widget child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: <Widget>[
          // توهج خلفي
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 1.1,
                  colors: <Color>[
                    AppColors.electricBlue.withOpacity(0.22),
                    AppColors.darkBackground,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.electricBlue.withOpacity(0.45),
                            blurRadius: 60,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(34),
                        child: Image.asset(
                          'assets/logo.png',
                          width: 168,
                          height: 168,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'ARSLAN SMART',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        color: AppColors.pureWhite,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 60,
                      height: 2,
                      decoration: const BoxDecoration(
                        gradient: AppColors.silverGradient,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'متجرك الذكي بكل احترافية',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        color: AppColors.metallicSilver.withOpacity(0.85),
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 46),
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.electricBlue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: Text(
              'الإصدار 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.metallicSilverDark.withOpacity(0.7),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteDecider extends StatelessWidget {
  const _RouteDecider();

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }
    return auth.isAdmin ? const AdminShell() : const CustomerShell();
  }
}
