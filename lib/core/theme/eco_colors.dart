import 'package:flutter/material.dart';

/// Colour tokens for **EcoGuide — Little Green World**.
///
/// The nine palette colours from the V2 brief come first. The older token
/// names below them are kept (re-mapped to the new palette) so every screen
/// that has not been redesigned yet still compiles and already picks up the
/// warmer look.
class EcoColors {
  EcoColors._();

  // ---- V2 palette -------------------------------------------------------
  static const Color meadow = Color(0xFF477C32); // Meadow Green
  static const Color leaf = Color(0xFF86B94D); // Fresh Leaf Green
  static const Color pistachio = Color(0xFFBFE18B); // Pistachio
  static const Color vanilla = Color(0xFFFFF9EB); // Vanilla Cream
  static const Color sunshine = Color(0xFFFFD36B); // Sunshine Yellow
  static const Color peachOrange = Color(0xFFF5A35C); // Peach Orange
  static const Color turquoise = Color(0xFF9DDDDC); // Soft Turquoise
  static const Color sky = Color(0xFF86BCE8); // Sky Blue
  static const Color deepForest = Color(0xFF304528); // Deep Forest Text

  // "Lip" shades used under chunky buttons and tactile cards.
  static const Color meadowDark = Color(0xFF2F5A20);
  static const Color sunshineDark = Color(0xFFE2AE3C);
  static const Color peachDark = Color(0xFFD9803A);
  static const Color skyDark = Color(0xFF5E97C8);
  static const Color cardLip = Color(0xFFEADFBC);

  // ---- Legacy names, mapped onto the new palette -------------------------
  static const Color forest = meadow;
  static const Color primary = Color(0xFF5B9A36);
  static const Color sage = Color(0xFFB4D48F);
  static const Color softGreen = Color(0xFFE4F2C8);
  static const Color lime = pistachio;

  static const Color ivory = vanilla;
  static const Color cream = Color(0xFFFFF1D0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEFE2BD);

  static const Color butter = Color(0xFFFFE9A8);
  static const Color powder = Color(0xFFD3E8FA);
  static const Color peach = Color(0xFFFFDDC2);
  static const Color lavender = Color(0xFFE6DCF7);

  static const Color textPrimary = deepForest;
  static const Color textSecondary = Color(0xFF5E7152);
  static const Color textMuted = Color(0xFF8A9A7C); // hints / decoration only

  // Semantic
  static const Color success = Color(0xFF3B8A45);
  static const Color warning = Color(0xFFA66C1D);
  static const Color error = Color(0xFFBF4A3F);
  static const Color info = Color(0xFF3E7FB5);

  static const Color successTint = Color(0xFFE0F3D2);
  static const Color warningTint = Color(0xFFFFEFC9);
  static const Color errorTint = Color(0xFFFFE1DB);
  static const Color infoTint = Color(0xFFDDEEFB);
}
