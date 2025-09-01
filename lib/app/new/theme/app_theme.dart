import 'package:flutter/material.dart';

class AppTheme {
  // Color constants matching the HTML CSS variables
  static const Color primaryStart = Color(0xFF667eea);
  static const Color primaryEnd = Color(0xFF764ba2);
  static const Color secondaryStart = Color(0xFFf093fb);
  static const Color secondaryEnd = Color(0xFFf5576c);
  static const Color successStart = Color(0xFF4facfe);
  static const Color successEnd = Color(0xFF00f2fe);
  static const Color warningStart = Color(0xFFfa709a);
  static const Color warningEnd = Color(0xFFfee140);
  static const Color taxStart = Color(0xFF10b981);
  static const Color taxEnd = Color(0xFF059669);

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
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    colors: [primaryStart, primaryEnd],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    colors: [secondaryStart, secondaryEnd],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    colors: [successStart, successEnd],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    colors: [warningStart, warningEnd],
  );

  static const LinearGradient taxGradient = LinearGradient(
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    colors: [taxStart, taxEnd],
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

  static BoxShadow fabShadow = BoxShadow(
    color: primaryStart.withOpacity(0.3),
    blurRadius: 16,
    offset: const Offset(0, 8),
  );

  static BoxShadow hoverShadow = BoxShadow(
    color: Colors.black.withOpacity(0.15),
    blurRadius: 25,
    offset: const Offset(0, 8),
    spreadRadius: -5,
  );

  // Border radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 20.0;
  static const double borderRadiusCircle = 50.0;

  // Spacing
  static const double spacingXs = 5.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 20.0;
  static const double spacingXxl = 24.0;
  static const double spacingXxxl = 30.0;
  static const double spacingHuge = 40.0;
  static const double spacingMassive = 60.0;

  // Font sizes
  static const double fontSizeXs = 12.0;
  static const double fontSizeSm = 14.0;
  static const double fontSizeMd = 16.0;
  static const double fontSizeLg = 18.0;
  static const double fontSizeXl = 20.0;
  static const double fontSizeXxl = 24.0;
  static const double fontSizeXxxl = 28.0;
  static const double fontSizeHuge = 32.0;
  static const double fontSizeMassive = 40.0;
  static const double fontSizeGigantic = 48.0;

  // Font weights
  static const FontWeight fontWeightLight = FontWeight.w300;
  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;

  // Animation durations
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // Icon sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 40.0;
  static const double iconSizeHuge = 50.0;

  // Button sizes
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 44.0;
  static const double buttonHeightLarge = 56.0;

  // FAB constants
  static const double fabSize = 60.0;
  static const double fabPositionBottom = 30.0;
  static const double fabPositionRight = 30.0;

  // AppBar height
  static const double appBarHeight = 60.0;

  // Theme data
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    fontFamily: 'Roboto',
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
        side: const BorderSide(color: lightBorderColor, width: 1),
      ),
      shadowColor: Colors.black.withOpacity(0.1),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXl,
          vertical: spacingMd,
        ),
        minimumSize: const Size(double.infinity, buttonHeightMedium),
        textStyle: const TextStyle(
          fontSize: fontSizeMd,
          fontWeight: fontWeightSemiBold,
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
        borderSide: const BorderSide(color: primaryStart, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: statusOverdueText),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLg,
        vertical: spacingMd,
      ),
      labelStyle: const TextStyle(
        color: lightTextSecondary,
        fontSize: fontSizeMd,
        fontWeight: fontWeightMedium,
      ),
      hintStyle: const TextStyle(
        color: lightTextSecondary,
        fontSize: fontSizeMd,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: lightTextPrimary,
        fontSize: fontSizeXxl,
        fontWeight: fontWeightBold,
      ),
      iconTheme: IconThemeData(
        color: lightTextPrimary,
        size: iconSizeMedium,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryStart,
      foregroundColor: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadiusCircle),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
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
        side: const BorderSide(color: darkBorderColor, width: 1),
      ),
      shadowColor: Colors.black.withOpacity(0.3),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXl,
          vertical: spacingMd,
        ),
        minimumSize: const Size(double.infinity, buttonHeightMedium),
        textStyle: const TextStyle(
          fontSize: fontSizeMd,
          fontWeight: fontWeightSemiBold,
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
        borderSide: const BorderSide(color: primaryStart, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusSmall),
        borderSide: const BorderSide(color: statusOverdueText),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLg,
        vertical: spacingMd,
      ),
      labelStyle: const TextStyle(
        color: darkTextSecondary,
        fontSize: fontSizeMd,
        fontWeight: fontWeightMedium,
      ),
      hintStyle: const TextStyle(
        color: darkTextSecondary,
        fontSize: fontSizeMd,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: darkTextPrimary,
        fontSize: fontSizeXxl,
        fontWeight: fontWeightBold,
      ),
      iconTheme: IconThemeData(
        color: darkTextPrimary,
        size: iconSizeMedium,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryStart,
      foregroundColor: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadiusCircle),
      ),
    ),
  );

  // Helper methods
  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightTextPrimary
        : darkTextPrimary;
  }

  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightTextSecondary
        : darkTextSecondary;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightCardBg
        : darkCardBg;
  }

  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightBorderColor
        : darkBorderColor;
  }

  static BoxShadow getShadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightShadow
        : darkShadow;
  }
}
