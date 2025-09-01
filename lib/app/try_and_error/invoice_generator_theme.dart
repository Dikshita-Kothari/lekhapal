import 'package:flutter/material.dart';

class InvoiceGeneratorTheme {
  // Color constants matching the HTML CSS variables
  static const Color primaryStart = Color(0xFF667eea);
  static const Color primaryEnd = Color(0xFF764ba2);
  static const Color secondaryStart = Color(0xFFf093fb);
  static const Color secondaryEnd = Color(0xFFf5576c);
  static const Color successStart = Color(0xFF4facfe);
  static const Color successEnd = Color(0xFF00f2fe);
  static const Color warningStart = Color(0xFFfa709a);
  static const Color warningEnd = Color(0xFFfee140);

  // Light theme colors
  static const Color lightBgColor = Color(0xFFf8fafc);
  static const Color lightCardBg = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1a202c);
  static const Color lightTextSecondary = Color(0xFF718096);
  static const Color lightBorderColor = Color(0xFFe2e8f0);

  // Dark theme colors
  static const Color darkBgColor = Color(0xFF1a202c);
  static const Color darkCardBg = Color(0xFF2d3748);
  static const Color darkTextPrimary = Color(0xFFf7fafc);
  static const Color darkTextSecondary = Color(0xFFa0aec0);
  static const Color darkBorderColor = Color(0xFF4a5568);

  // Status colors
  static const Color statusPaidBg = Color(0xFFd1fae5);
  static const Color statusPaidText = Color(0xFF065f46);
  static const Color statusPendingBg = Color(0xFFfef3c7);
  static const Color statusPendingText = Color(0xFF92400e);
  static const Color statusOverdueBg = Color(0xFFfee2e2);
  static const Color statusOverdueText = Color(0xFF991b1b);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryStart, primaryEnd],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryStart, secondaryEnd],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [successStart, successEnd],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warningStart, warningEnd],
  );

  // Shadows
  static BoxShadow lightShadow = BoxShadow(
    color: Colors.black.withOpacity(0.1),
    blurRadius: 6,
    offset: const Offset(0, 4),
    spreadRadius: -1,
  );

  static BoxShadow darkShadow = BoxShadow(
    color: Colors.black.withOpacity(0.3),
    blurRadius: 6,
    offset: const Offset(0, 4),
    spreadRadius: -1,
  );

  static BoxShadow primaryShadow = BoxShadow(
    color: primaryStart.withOpacity(0.3),
    blurRadius: 16,
    offset: const Offset(0, 8),
  );

  // Border radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusCircle = 50.0;

  // Spacing
  static const double spacingXs = 5.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 20.0;
  static const double spacingXxl = 24.0;
  static const double spacingXxxl = 30.0;

  // Font sizes
  static const double fontSizeXs = 12.0;
  static const double fontSizeSm = 14.0;
  static const double fontSizeMd = 16.0;
  static const double fontSizeLg = 24.0;
  static const double fontSizeXl = 28.0;

  // Theme data
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
    scaffoldBackgroundColor: lightBgColor,
    colorScheme: const ColorScheme.light(
      primary: primaryStart,
      secondary: secondaryStart,
      surface: lightCardBg,
      background: lightBgColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: lightTextPrimary,
      onBackground: lightTextPrimary,
    ),
    cardTheme: CardThemeData(
      color: lightCardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadiusLarge),
        side: const BorderSide(color: lightBorderColor),
      ),
      shadowColor: Colors.black.withOpacity(0.1),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXl,
          vertical: spacingMd,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: lightBgColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: lightBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: lightBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: primaryStart),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLg,
        vertical: spacingMd,
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
    scaffoldBackgroundColor: darkBgColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryStart,
      secondary: secondaryStart,
      surface: darkCardBg,
      background: darkBgColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: darkTextPrimary,
      onBackground: darkTextPrimary,
    ),
    cardTheme: CardThemeData(
      color: darkCardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadiusLarge),
        side: const BorderSide(color: darkBorderColor),
      ),
      shadowColor: Colors.black.withOpacity(0.3),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXl,
          vertical: spacingMd,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkBgColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: darkBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: darkBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: primaryStart),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLg,
        vertical: spacingMd,
      ),
    ),
  );
}