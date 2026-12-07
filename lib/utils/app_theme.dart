import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colour palette: deep navy, royal blue, soft sky blue, white, light grey
/// and a subtle teal accent.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF0B1F4B);
  static const Color royalBlue = Color(0xFF1D5FE0);
  static const Color skyBlue = Color(0xFFE6F1FF);
  static const Color skyBlueDeep = Color(0xFFBFDBFE);
  static const Color teal = Color(0xFF12A8A0);
  static const Color tealSoft = Color(0xFFE0F5F3);
  static const Color background = Color(0xFFF4F7FB);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textSecondary = Color(0xFF5B6B86);
  static const Color disabled = Color(0xFFCBD5E1);
  static const Color danger = Color(0xFFD92D20);
  static const Color dangerSoft = Color(0xFFFEE4E2);

  /// Used sparingly: primary buttons and the hero card only.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2F6FED), Color(0xFF1A4FC4)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1F4B), Color(0xFF1D5FE0)],
  );
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x120B1F4B), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0D0B1F4B), blurRadius: 8, offset: Offset(0, 3)),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x401D5FE0), blurRadius: 14, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(color: Color(0x4D0B1F4B), blurRadius: 24, offset: Offset(0, 12)),
  ];
}

class AppText {
  AppText._();

  static const TextStyle headline = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.navy,
    height: 1.15,
  );

  static const TextStyle title = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,
  );
}

/// Screen-size helpers so layouts adapt from small phones to tablets.
class Responsive {
  Responsive._();

  static const double maxContentWidth = 680;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) return 14;
    if (width < 600) return 20;
    return 32;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.royalBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.royalBlue,
      onPrimary: Colors.white,
      secondary: AppColors.teal,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.navy,
      error: AppColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: AppColors.navy,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.royalBlue,
        foregroundColor: Colors.white,
        elevation: 4,
        extendedTextStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.royalBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.royalBlue,
      ),
    );
  }

  /// Shared look for every text field.
  static InputDecoration inputDecoration({
    required String label,
    String? hint,
    IconData? icon,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      errorMaxLines: 3,
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: AppColors.textSecondary, size: 22),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _border(AppColors.border),
      enabledBorder: _border(AppColors.border),
      focusedBorder: _border(AppColors.royalBlue, 1.8),
      errorBorder: _border(AppColors.danger),
      focusedErrorBorder: _border(AppColors.danger, 1.8),
    );
  }

  static OutlineInputBorder _border(Color color, [double width = 1.2]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
