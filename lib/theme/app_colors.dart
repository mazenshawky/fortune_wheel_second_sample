import 'dart:ui';

/// Central color palette for the Fortune Wheel app.
///
/// All colors come from the design system provided by the client.
/// Use these constants across all screens and widgets instead of
/// hard-coding color values.
class AppColors {
  AppColors._(); // prevent instantiation

  // ── Primary ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF805AA5);
  static const Color darkPrimary = Color(0xFF603788);

  // ── Purple palette ─────────────────────────────────────────────────
  static const Color royalPurple = Color(0xFF7948A9);
  static const Color mediumSlateBlue = Color(0xFF7455F6);
  static const Color lightSlateBlue = Color(0xFF6979F8);
  static const Color rebeccaPurple = Color(0xFF5E309D);
  static const Color floralLavender = Color(0xFFA887EA);
  static const Color indigoLavender = Color(0xFF9662E5);
  static const Color africanViolet = Color(0xFFAA8EC5);
  static const Color richLavender = Color(0xFFA476D2);
  static const Color violet = Color(0x1AE38083);
  static const Color darkOrchid = Color(0xFF873EC2);

  // ── Backgrounds ────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF8F5FC); // very light purple
  static const Color surfaceLight = Color(0xFFFFFDFF);

  // ── Segment colors (for the wheel) ─────────────────────────────────
  /// Alternating vibrant purples for wheel segments.
  static const List<Color> wheelSegments = [
    royalPurple,
    mediumSlateBlue,
    floralLavender,
    darkOrchid,
    indigoLavender,
    lightSlateBlue,
    richLavender,
    rebeccaPurple,
  ];
}
