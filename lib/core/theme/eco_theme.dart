import 'package:flutter/material.dart';

import 'eco_colors.dart';
import 'eco_tokens.dart';

/// Central Material 3 theme. Every screen inherits from here.
ThemeData buildEcoTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: EcoColors.leaf,
    brightness: Brightness.light,
  ).copyWith(
    primary: EcoColors.meadow,
    onPrimary: Colors.white,
    secondary: EcoColors.leaf,
    onSecondary: EcoColors.deepForest,
    tertiary: EcoColors.peachOrange,
    primaryContainer: EcoColors.softGreen,
    onPrimaryContainer: EcoColors.meadow,
    surface: Colors.white,
    onSurface: EcoColors.textPrimary,
    error: EcoColors.error,
    outline: EcoColors.border,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EcoColors.vanilla,
    canvasColor: EcoColors.vanilla,
    splashFactory: InkRipple.splashFactory,
    textTheme: TextTheme(
      headlineMedium: EcoText.pageTitle,
      titleLarge: EcoText.section,
      titleMedium: EcoText.cardTitle,
      bodyLarge: EcoText.body,
      bodyMedium: EcoText.body.copyWith(fontSize: 14.5),
      bodySmall: EcoText.caption,
      labelLarge: EcoText.button,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: EcoColors.vanilla,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: EcoText.section,
      iconTheme: const IconThemeData(color: EcoColors.textPrimary),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: EcoColors.deepForest,
      contentTextStyle: EcoText.body.copyWith(color: Colors.white, fontSize: 14.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EcoRadius.chip)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: EcoColors.vanilla,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(EcoRadius.sheet)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: EcoColors.border, thickness: 1.5, space: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: EcoColors.meadow),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : EcoColors.textMuted),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? EcoColors.meadow : EcoColors.border),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: EcoText.body.copyWith(color: EcoColors.textMuted),
      border: _outline(EcoColors.border),
      enabledBorder: _outline(EcoColors.border),
      focusedBorder: _outline(EcoColors.meadow, width: 2.2),
      errorBorder: _outline(EcoColors.error),
      focusedErrorBorder: _outline(EcoColors.error, width: 2.2),
    ),
  );
}

OutlineInputBorder _outline(Color c, {double width = 2}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(EcoRadius.button),
      borderSide: BorderSide(color: c, width: width),
    );
