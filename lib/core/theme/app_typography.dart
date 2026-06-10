import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:livrauto/core/constants/app_colors.dart';

abstract final class AppTypography {
  static TextTheme get textTheme {
    final jakarta = GoogleFonts.plusJakartaSansTextTheme();
    final publicSans = GoogleFonts.publicSansTextTheme();

    return TextTheme(
      displayLarge: jakarta.displayLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
        letterSpacing: -0.02 * 32,
        color: AppColors.onSurface,
      ),
      headlineMedium: jakarta.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 32 / 24,
        color: AppColors.onSurface,
      ),
      headlineSmall: jakarta.headlineSmall?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20,
        color: AppColors.onSurface,
      ),
      bodyLarge: publicSans.bodyLarge?.copyWith(
        fontSize: 18,
        height: 26 / 18,
        color: AppColors.onSurface,
      ),
      bodyMedium: publicSans.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        color: AppColors.onSurface,
      ),
      labelMedium: publicSans.labelMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: AppColors.onSurfaceVariant,
      ),
      titleLarge: currencyDisplay,
    );
  }

  static TextStyle get currencyDisplay => GoogleFonts.publicSans(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 28 / 22,
        color: AppColors.primaryContainer,
      );
}
