import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Shows assets/images/app_logo.png. If the file is missing, a clean
/// placeholder icon is shown instead of an error.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/app_logo.png',
        fit: BoxFit.contain,
        // Decode at display size instead of the full 1254 px image.
        cacheWidth: (size * pixelRatio).round(),
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _Placeholder(size: size),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: AppShadows.card,
      ),
      child: Icon(Icons.school_rounded, color: Colors.white, size: size * 0.5),
    );
  }
}
