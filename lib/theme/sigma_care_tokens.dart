import 'package:flutter/material.dart';

/// Sigma Care design tokens, copied from the website
/// (`resources/themes/theme_sigma_care/DESIGN.md` and `sigma-care.css`).
/// Screens use these instead of writing colors or radii by hand.
class SigmaCare {
  SigmaCare._();

  static const String fontFamily = 'Care';

  // Colors
  static const Color primary = Color(0xFF1A428A);
  static const Color primaryDark = Color(0xFF14356F);
  static const Color primaryLight = Color(0xFFEDF2FB);
  static const Color ink = Color(0xFF172942);
  static const Color muted = Color(0xFF52627A);
  static const Color placeholder = Color(0xFF59677D);
  static const Color page = Color(0xFFF4F7FB);
  static const Color surface = Colors.white;
  static const Color productSurface = Color(0xFFF8FAFF);
  static const Color border = Color(0xFFDCE4F0);
  static const Color subtleBorder = Color(0xFFE1E8F2);
  static const Color gold = Color(0xFFF5A623);
  static const Color success = Color(0xFF11875D);
  static const Color warning = Color(0xFFB26A00);
  static const Color warningSurface = Color(0xFFFFF3D9);
  static const Color danger = Color(0xFFC62828);

  // Radii
  static const double radiusField = 10;
  static const double radiusControl = 12;
  static const double radiusProduct = 14;
  static const double radiusCard = 16;
  static const double radiusHero = 18;
  static const double radiusShelf = 20;
  static const double radiusPill = 50;

  // Spacing
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
}
