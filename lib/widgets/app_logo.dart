import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شعار التطبيق: يعرض الشعار المرفوع من لوحة التحكم أو الشعار الافتراضي المرفق.
class AppLogo extends StatelessWidget {
  final double size;
  final String? networkUrl;
  final bool showGlow;
  final bool addBorder;

  const AppLogo({
    super.key,
    this.size = 72,
    this.networkUrl,
    this.showGlow = true,
    this.addBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        border: addBorder
            ? Border.all(
                color: AppColors.electricBlue.withOpacity(0.45),
                width: 1.2,
              )
            : null,
        boxShadow: showGlow
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.electricBlue.withOpacity(0.30),
                  blurRadius: size * 0.30,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: (networkUrl != null && networkUrl!.trim().isNotEmpty)
          ? CachedNetworkImage(
              imageUrl: networkUrl!,
              fit: BoxFit.cover,
              placeholder: (BuildContext context, String url) =>
                  _fallback(context),
              errorWidget:
                  (BuildContext context, String url, Object error) =>
                      _fallback(context),
            )
          : _fallback(context),
    );
  }

  Widget _fallback(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      fit: BoxFit.cover,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return Container(
          color: AppColors.darkSurface,
          alignment: Alignment.center,
          child: Text(
            'A',
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.w800,
              color: AppColors.metallicSilver,
            ),
          ),
        );
      },
    );
  }
}
