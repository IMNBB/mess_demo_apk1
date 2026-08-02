import 'package:flutter/material.dart';

/// Centralized design tokens for the app.
///
/// Keeping colors, radii, spacing and shadows in one place keeps every screen
/// visually consistent and makes future tweaks a single-file change.
///
/// Direction: a clean, white, airy UI with one confident fresh-green brand
/// accent and calm neutrals. Status moments (pending / rejected) get their own
/// soft tints so they read instantly without shouting.
class AppColors {
  const AppColors._();

  // ---- Brand -------------------------------------------------------------

  /// Deep fresh emerald – used for primary buttons, links and key icons.
  /// Dark enough to stay readable with white text on top.
  static const Color primary = Color(0xFF0E7A4F);

  /// Vivid emerald – used for soft tints, selected fills and accents
  /// (never carries white text directly, so it can stay bright).
  static const Color primaryBright = Color(0xFF16A56D);

  /// Pending / "in review" accent.
  static const Color amber = Color(0xFFEA9A1F);

  /// Rejected / problem accent.
  static const Color danger = Color(0xFFD64545);

  // ---- Surfaces ----------------------------------------------------------

  /// App background – a whisper-soft white so white cards lift cleanly.
  static const Color background = Color(0xFFF7F9F8);

  /// Card / surface fill.
  static const Color card = Colors.white;

  /// Hairline border for cards, tiles and inputs.
  static const Color border = Color(0xFFECEFED);

  // ---- Text --------------------------------------------------------------

  /// Primary text.
  static const Color textPrimary = Color(0xFF16201B);

  /// Muted / secondary text (replaces scattered Colors.black54).
  static const Color textMuted = Color(0xFF69736D);

  // ---- Soft tints (icon chips, status pills) -----------------------------

  static const Color primarySoft = Color(0xFFE7F4EE);
  static const Color amberSoft = Color(0xFFFCF1DD);
  static const Color dangerSoft = Color(0xFFFBE7E7);
}

/// Corner radii used across the app.
class AppRadius {
  const AppRadius._();

  static const double field = 14;
  static const double button = 14;
  static const double chip = 12;
  static const double card = 18;
}

/// Shared shadows. Kept very soft so the UI stays clean and airy, not heavy.
class AppShadows {
  const AppShadows._();

  /// Subtle lift for cards on the off-white background.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F16201B),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  /// Slightly stronger shadow for floating / hero elements.
  static const List<BoxShadow> raised = [
    BoxShadow(
      color: Color(0x1A0E7A4F),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];
}
