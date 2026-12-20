import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

/// هيكل تحميل متحرك (Shimmer) لعناصر القوائم.
class ShimmerBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF16224A) : const Color(0xFFE4E9F4),
      highlightColor:
          isDark ? const Color(0xFF22325F) : const Color(0xFFF5F8FF),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceAlt,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// شبكة تحميل على شكل بطاقات منتجات.
class ProductGridSkeleton extends StatelessWidget {
  final int count;
  final int columns;

  const ProductGridSkeleton({super.key, this.count = 6, this.columns = 2});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (BuildContext context, int index) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: ShimmerBox(height: double.infinity, radius: 16)),
            SizedBox(height: 10),
            ShimmerBox(height: 14, width: 120, radius: 6),
            SizedBox(height: 8),
            ShimmerBox(height: 12, width: 70, radius: 6),
          ],
        );
      },
    );
  }
}

/// قائمة تحميل على شكل صفوف.
class ListSkeleton extends StatelessWidget {
  final int count;
  final double height;

  const ListSkeleton({super.key, this.count = 6, this.height = 84});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) =>
          ShimmerBox(height: height, radius: 16),
    );
  }
}
