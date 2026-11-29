import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';

/// The storefront theme. Colors, font and radii follow the Sigma Care website.
/// The parameters are kept for existing callers; the brand colors are fixed.
ThemeData light({Color? primaryColor, Color? secondaryColor}) => ThemeData(
      fontFamily: SigmaCare.fontFamily,
      primaryColor: SigmaCare.primary,
      brightness: Brightness.light,
      highlightColor: Colors.white,
      hintColor: SigmaCare.muted,
      splashColor: Colors.transparent,
      cardColor: SigmaCare.surface,
      scaffoldBackgroundColor: SigmaCare.page,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: SigmaCare.ink, height: 1.7),
        bodyMedium: TextStyle(color: SigmaCare.primary, height: 1.7),
        bodySmall: TextStyle(color: SigmaCare.muted),
        titleMedium: TextStyle(color: SigmaCare.muted),
      ),
      colorScheme: const ColorScheme.light(
        primary: SigmaCare.primary,
        secondary: SigmaCare.primary,
        tertiary: SigmaCare.warning,
        tertiaryContainer: SigmaCare.primaryLight,
        onTertiaryContainer: SigmaCare.ink,
        onPrimary: Colors.white,
        surface: SigmaCare.surface,
        onSurface: SigmaCare.ink,
        onSurfaceVariant: SigmaCare.muted,
        onSecondary: Colors.white,
        error: Color(0xFFB3261E),
        onSecondaryContainer: SigmaCare.ink,
        outline: SigmaCare.border,
        outlineVariant: SigmaCare.subtleBorder,
        onTertiary: SigmaCare.ink,
        shadow: Color(0xFF66717C),
        primaryContainer: SigmaCare.primaryLight,
        onPrimaryContainer: SigmaCare.ink,
        secondaryContainer: SigmaCare.primaryLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SigmaCare.page,
        foregroundColor: SigmaCare.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
            fontFamily: SigmaCare.fontFamily,
            color: SigmaCare.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700),
      ),
      iconTheme: const IconThemeData(color: SigmaCare.ink),
      dividerColor: SigmaCare.subtleBorder,
      cardTheme: CardThemeData(
        color: SigmaCare.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
            side: const BorderSide(color: SigmaCare.subtleBorder)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SigmaCare.primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
              fontFamily: SigmaCare.fontFamily, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SigmaCare.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SigmaCare.primary,
          side: const BorderSide(color: SigmaCare.border),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: SigmaCare.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SigmaCare.surface,
        hintStyle: const TextStyle(color: SigmaCare.placeholder),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusField),
            borderSide: const BorderSide(color: SigmaCare.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusField),
            borderSide: const BorderSide(color: SigmaCare.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusField),
            borderSide: const BorderSide(color: SigmaCare.primary, width: 1.4)),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: SigmaCare.primaryLight,
        labelStyle: TextStyle(color: SigmaCare.primary),
        side: BorderSide.none,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: SigmaCare.primaryLight,
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: SigmaCare.primary),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      }),
    );
