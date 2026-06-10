import 'package:flutter/material.dart';

abstract final class AppColors {
  // Material 3 tokens (Design.md)
  static const Color background = Color(0xFFF8F9FA);
  static const Color onBackground = Color(0xFF191C1D);
  static const Color surface = Color(0xFFF8F9FA);
  static const Color surfaceBright = Color(0xFFF8F9FA);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF3F4F5);
  static const Color surfaceContainer = Color(0xFFEDEEEF);
  static const Color onSurface = Color(0xFF191C1D);
  static const Color onSurfaceVariant = Color(0xFF424751);
  static const Color outline = Color(0xFF737782);
  static const Color outlineVariant = Color(0xFFC2C6D3);
  static const Color inputBorder = Color(0xFFE5E7EB);

  static const Color primary = Color(0xFF003E7E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF1A56A0);
  static const Color onPrimaryContainer = Color(0xFFB3CDFF);

  static const Color secondary = Color(0xFF086B53);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFA0F3D4);
  static const Color onSecondaryContainer = Color(0xFF167159);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);

  // Brand aliases
  static const Color brandBlue = primaryContainer;
  static const Color accent = secondary;

  static const Color textPrimary = onSurface;
  static const Color textSecondary = onSurfaceVariant;

  // Status (Design.md)
  static const Color statusEnCours = Color(0xFFFBBF24);
  static const Color statusEnCoursText = Color(0xFF78350F);
  static const Color statusLivre = Color(0xFF10B981);
  static const Color statusLivreText = Color(0xFFFFFFFF);
  static const Color statusEnAttente = Color(0xFF6B7280);
  static const Color statusEnAttenteText = Color(0xFFFFFFFF);
  static const Color statusAnnule = Color(0xFF6B7280);
  static const Color statusAnnuleText = Color(0xFFFFFFFF);

  static const Color cardShadow = Color(0x0D000000);
  static const Color fabShadow = Color(0x1F000000);
}
