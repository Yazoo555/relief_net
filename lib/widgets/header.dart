import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 36,
    this.iconSize = 20,
    this.radius = 10,
  });

  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.health_and_safety_outlined,
        color: AppColors.white,
        size: iconSize,
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.showBack = false,
    this.onBack,
    this.showSos = false,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final bool showSos;

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (showBack) ...[
            SizedBox(
              width: 40,
              height: 40,
              child: OutlinedButton(
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: AppColors.text,
                  backgroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Icon(Icons.arrow_back_ios_new, size: 18),
              ),
            ),
            const SizedBox(width: 12),
          ],
          const AppLogo(),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Relief Net',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (showSos)
            SizedBox(
              width: 52,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _showComingSoon(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sosBackground,
                  foregroundColor: AppColors.sosText,
                  surfaceTintColor: AppColors.transparent,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('SOS'),
              ),
            ),
        ],
      ),
    );
  }
}
