import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// عدّاد كمية (+ / -).
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final int max;
  final double size;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.max = 999,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.electricBlue.withOpacity(0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Button(
            icon: Icons.remove_rounded,
            onTap: onDecrement,
            size: size,
          ),
          Container(
            constraints: BoxConstraints(minWidth: size),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
          _Button(
            icon: Icons.add_rounded,
            onTap: quantity >= max ? null : onIncrement,
            size: size,
          ),
        ],
      ),
    );
  }
}

class _Button extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  const _Button({required this.icon, required this.onTap, required this.size});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? AppColors.metallicSilverDark.withOpacity(0.4)
              : AppColors.electricBlue,
        ),
      ),
    );
  }
}
