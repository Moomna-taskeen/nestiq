import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryLight = Color(0xFF006C5B);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color primaryContainerLight = Color(0xFF75F8DF);
  static const Color onPrimaryContainerLight = Color(0xFF00201B);
  
  static const Color secondaryLight = Color(0xFF4A635E);
  static const Color onSecondaryLight = Color(0xFFFFFFFF);
  static const Color secondaryContainerLight = Color(0xFFCCE8E2);
  static const Color onSecondaryContainerLight = Color(0xFF05201B);
  
  static const Color errorLight = Color(0xFFBA1A1A);
  static const Color onErrorLight = Color(0xFFFFFFFF);
  static const Color errorContainerLight = Color(0xFFFFDAD6);
  static const Color onErrorContainerLight = Color(0xFF410002);
  
  static const Color backgroundLight = Color(0xFFFAFDFA);
  static const Color onBackgroundLight = Color(0xFF191C1B);
  static const Color surfaceLight = Color(0xFFFAFDFA);
  static const Color onSurfaceLight = Color(0xFF191C1B);

  static const Color primaryDark = Color(0xFF53DBC3);
  static const Color onPrimaryDark = Color(0xFF00382E);
  static const Color primaryContainerDark = Color(0xFF005044);
  static const Color onPrimaryContainerDark = Color(0xFF75F8DF);
  
  static const Color secondaryDark = Color(0xFFB1CCC6);
  static const Color onSecondaryDark = Color(0xFF1C3530);
  static const Color secondaryContainerDark = Color(0xFF334B46);
  static const Color onSecondaryContainerDark = Color(0xFFCCE8E2);
  
  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color onErrorDark = Color(0xFF690005);
  static const Color errorContainerDark = Color(0xFF93000A);
  static const Color onErrorContainerDark = Color(0xFFFFDAD6);
  
  static const Color backgroundDark = Color(0xFF191C1B);
  static const Color onBackgroundDark = Color(0xFFE0E3E1);
  static const Color surfaceDark = Color(0xFF191C1B);
  static const Color onSurfaceDark = Color(0xFFE0E3E1);

  static final TextTheme _textTheme = TextTheme(
    displayLarge: const TextStyle(fontSize: 57, fontWeight: FontWeight.w400, letterSpacing: -0.25),
    displayMedium: const TextStyle(fontSize: 45, fontWeight: FontWeight.w400, letterSpacing: 0.0),
    displaySmall: const TextStyle(fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: 0.0),
    headlineLarge: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400, letterSpacing: 0.0),
    headlineMedium: const TextStyle(fontSize: 28, fontWeight: FontWeight.w400, letterSpacing: 0.0),
    headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400, letterSpacing: 0.0),
    titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: 0.0),
    titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15),
    titleSmall: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
    bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
    bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
    bodySmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4),
    labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
    labelMedium: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
    labelSmall: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryLight,
        onPrimary: onPrimaryLight,
        primaryContainer: primaryContainerLight,
        onPrimaryContainer: onPrimaryContainerLight,
        secondary: secondaryLight,
        onSecondary: onSecondaryLight,
        secondaryContainer: secondaryContainerLight,
        onSecondaryContainer: onSecondaryContainerLight,
        error: errorLight,
        onError: onErrorLight,
        errorContainer: errorContainerLight,
        onErrorContainer: onErrorContainerLight,
        surface: surfaceLight,
        onSurface: onSurfaceLight,
      ),
      scaffoldBackgroundColor: backgroundLight,
      textTheme: _textTheme,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: primaryDark,
        onPrimary: onPrimaryDark,
        primaryContainer: primaryContainerDark,
        onPrimaryContainer: onPrimaryContainerDark,
        secondary: secondaryDark,
        onSecondary: onSecondaryDark,
        secondaryContainer: secondaryContainerDark,
        onSecondaryContainer: onSecondaryContainerDark,
        error: errorDark,
        onError: onErrorDark,
        errorContainer: errorContainerDark,
        onErrorContainer: onErrorContainerDark,
        surface: surfaceDark,
        onSurface: onSurfaceDark,
      ),
      scaffoldBackgroundColor: backgroundDark,
      textTheme: _textTheme,
    );
  }
}
