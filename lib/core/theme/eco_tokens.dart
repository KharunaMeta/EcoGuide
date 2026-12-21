import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'eco_colors.dart';

/// 8-point spacing system.
class EcoSpacing {
  EcoSpacing._();
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal screen margin (16–24 dp).
  static const double screen = 20;
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: screen);
}

/// Rounder, friendlier shapes for the Little Green World look.
class EcoRadius {
  EcoRadius._();
  static const double chip = 16;
  static const double button = 28;
  static const double card = 24;
  static const double large = 28;
  static const double sheet = 32;
}

/// Soft, dimensional "tactile" shadows: a solid lip underneath plus a blurred glow.
class EcoShadows {
  EcoShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: EcoColors.cardLip, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x1A304528), blurRadius: 16, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x22304528), blurRadius: 14, offset: Offset(0, 6)),
  ];

  static List<BoxShadow> lip(Color color, {double depth = 5}) => [
        BoxShadow(color: color, offset: Offset(0, depth)),
      ];
}

/// Layout helpers so phone layouts do not stretch on tablets.
class EcoLayout {
  EcoLayout._();

  /// Widest content column used on large screens.
  static const double maxContentWidth = 600;

  /// Grid columns for tile grids, by available width.
  static int tileColumns(double width) {
    if (width >= 900) return 5;
    if (width >= 640) return 4;
    return 3;
  }
}

/// Typography: Fredoka for headings/branding/labels, Nunito for body text.
class EcoText {
  EcoText._();

  static TextStyle _heading(double size, FontWeight weight, {Color? color, double? height}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        fontWeight: weight,
        color: color ?? EcoColors.textPrimary,
        height: height,
      );

  static TextStyle _body(double size, FontWeight weight, {Color? color, double? height}) =>
      GoogleFonts.nunito(
        fontSize: size,
        fontWeight: weight,
        color: color ?? EcoColors.textPrimary,
        height: height,
      );

  static TextStyle get display => _heading(32, FontWeight.w600, height: 1.12);
  static TextStyle get pageTitle => _heading(28, FontWeight.w600, height: 1.15);
  static TextStyle get section => _heading(21, FontWeight.w600, height: 1.2);
  static TextStyle get cardTitle => _heading(17, FontWeight.w500, height: 1.2);
  static TextStyle get body => _body(15.5, FontWeight.w600, height: 1.4);
  static TextStyle get bodySecondary =>
      _body(14.5, FontWeight.w600, color: EcoColors.textSecondary, height: 1.4);
  static TextStyle get button => _heading(17, FontWeight.w600);
  static TextStyle get caption =>
      _body(12.5, FontWeight.w600, color: EcoColors.textSecondary, height: 1.3);
  static TextStyle get label => _heading(14, FontWeight.w500, height: 1.25);
}
