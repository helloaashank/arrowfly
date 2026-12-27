import 'package:flutter/material.dart';

/// Bundled Quicksand typography — replacement for `AppFonts.nunito(...)`.
///
/// The Quicksand TTFs ship in `assets/fonts/` and are declared in
/// `pubspec.yaml`, so text renders with zero network access (Poki blocks
/// all external requests and rejects runtime font fetching).
class AppFonts {
  AppFonts._();

  static const String family = 'Quicksand';

  /// Drop-in replacement for `AppFonts.nunito(...)` with the same
  /// named parameters used across the codebase.
  static TextStyle nunito({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? height,
    double? wordSpacing,
    TextBaseline? textBaseline,
    List<Shadow>? shadows,
    TextDecoration? decoration,
    Color? decorationColor,
    double? decorationThickness,
    String? fontFamily,
    String? package,
  }) {
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      height: height,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      shadows: shadows,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationThickness: decorationThickness,
      fontFamily: fontFamily ?? family,
      package: package,
    );
  }

  /// Drop-in replacement for `AppFonts.nunitoTextTheme(base)`.
  static TextTheme nunitoTextTheme(TextTheme base) {
    return base.apply(fontFamily: family);
  }
}
