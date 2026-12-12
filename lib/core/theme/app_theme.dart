import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../animation/reduced_motion.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static const double cardRadius = 26;
  static const double pillRadius = 30;
  static const double iconCircleSize = 42;
  static const double pagePadding = 20;
  static const double cardSpacing = 14;

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.dark,
        onPrimary: AppColors.surface,
        secondary: AppColors.accent,
        onSecondary: AppColors.dark,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
      ),
      splashFactory: InkRipple.splashFactory,
      // Transisi bawaan platform, menjadi fade saja saat gerak dikurangi.
      pageTransitionsTheme: MotionAwarePageTransitionsBuilder.theme(),
    );

    final textTheme = GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return base.copyWith(textTheme: textTheme);
  }

  static TextStyle onboardingTitle(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      height: 1.25,
    );
  }

  static TextStyle greeting(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle energyValue(BuildContext context) {
    return Theme.of(context).textTheme.displaySmall!.copyWith(
      fontSize: 34,
      fontWeight: FontWeight.w600,
      color: AppColors.accent,
      height: 1.1,
    );
  }

  static TextStyle temperatureValue(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 52,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
      height: 1.05,
    );
  }

  static TextStyle cardTitle(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.titleSmall!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: color ?? AppColors.textPrimary,
      height: 1.2,
    );
  }

  static TextStyle subtitle(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color ?? AppColors.textSecondary,
    );
  }
}
