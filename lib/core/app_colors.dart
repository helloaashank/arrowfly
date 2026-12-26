import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool isDark = false;

  static void updateTheme(bool dark) {
    isDark = dark;
  }

  // Brand
  static Color get primary => isDark
      ? const Color(0xFF7C8CFF)
      : const Color(0xFF1E88E5); // Bright blue
  static Color get primaryLight =>
      isDark ? const Color(0xFFA5B0FF) : const Color(0xFF42A5F5);
  static Color get primaryDark =>
      isDark ? const Color(0xFF4453C4) : const Color(0xFF1565C0);
  static Color get accent =>
      isDark ? const Color(0xFF7C8CFF) : const Color(0xFF1E88E5);
  static Color get accentGold =>
      isDark ? const Color(0xFFF2C14E) : const Color(0xFFF9A825);
  static Color get accentGreen =>
      isDark ? const Color(0xFF5ED6B3) : const Color(0xFF43A047);
  static Color get accentOrange =>
      isDark ? const Color(0xFFFFB067) : const Color(0xFFFB8C00);

  // Backgrounds
  static Color get background => isDark
      ? const Color(0xFF14172B)
      : const Color(0xFFFFF8E1); // Warm cream / midnight indigo
  static Color get surface => isDark
      ? const Color(0xFF212647)
      : const Color(0xFFFFFFFF); // Card surface
  static Color get surfaceLight => isDark
      ? const Color(0xFF353C6B)
      : const Color(0xFF90CAF9); // Sage green border/detail
  static Color get gridBg => isDark
      ? const Color(0xFF14172B)
      : const Color(0xFFFFF8E1); // Grid background

  // Arrow direction colors — colourful: Up=Blue, Down=Green, Left=Red, Right=Yellow
  static Color get arrowUp =>
      isDark ? const Color(0xFF64B5F6) : const Color(0xFF1E88E5); // Blue
  static Color get arrowDown =>
      isDark ? const Color(0xFF81C784) : const Color(0xFF43A047); // Green
  static Color get arrowLeft =>
      isDark ? const Color(0xFFFF8A80) : const Color(0xFFE53935); // Red
  static Color get arrowRight =>
      isDark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825); // Yellow

  // Difficulty colors
  static Color get easy =>
      isDark ? const Color(0xFF66BB6A) : const Color(0xFF43A047);
  static Color get medium =>
      isDark ? const Color(0xFFFFEE58) : const Color(0xFFFDD835);
  static Color get hard =>
      isDark ? const Color(0xFFFFA726) : const Color(0xFFFB8C00);
  static Color get expert =>
      isDark ? const Color(0xFFEF5350) : const Color(0xFFE53935);
  static Color get master =>
      isDark ? const Color(0xFFAB47BC) : const Color(0xFF8E24AA);

  // Text
  static Color get textPrimary =>
      isDark ? const Color(0xFFF1F3FF) : const Color(0xFF123B6D);
  static Color get textSecondary =>
      isDark ? const Color(0xFFB9C1EA) : const Color(0xFF1565C0);
  static Color get textMuted =>
      isDark ? const Color(0xFF8790C2) : const Color(0xFF5B8DC9);

  // UI Elements
  static Color get heartRed =>
      isDark ? const Color(0xFFFF6B6B) : const Color(0xFFE53935);

  /// Boss (purple) and god (red) levels, readable on either theme.
  static Color get boss =>
      isDark ? const Color(0xFFC58BE0) : const Color(0xFF8E24AA);
  static Color get god =>
      isDark ? const Color(0xFFFF7A6B) : const Color(0xFFD32F2F);
  static Color get heartEmpty =>
      isDark ? const Color(0xFF353C6B) : const Color(0xFFFFE0B2);
  static Color get streakFire =>
      isDark ? const Color(0xFFFF9F45) : const Color(0xFFD9711C);
  static Color get coinGold =>
      isDark ? const Color(0xFFF1C40F) : const Color(0xFFD69A00);
  static Color get starYellow =>
      isDark ? const Color(0xFFF2C14E) : const Color(0xFFE0A100);
  static Color get borderGlow =>
      isDark ? const Color(0xFF7C8CFF) : const Color(0xFF42A5F5);

  // ── Theme-aware Arrow Pair / Group Colors (15 Maximally Distinct Colors) ───
  // Distinct color categories — zero color repetition, zero shade overlap,
  // dark yellow, distinct red/pink/lavender/purple and distinct blue/indigo.
  static const List<Color> _groupColorsLight = [
    Color.fromARGB(255, 255, 0, 0), // 0: Pure Crimson Red (0°)
    Color.fromARGB(255, 93, 169, 255), // 1: Bright Electric Sky Blue (215°)
    Color(0xFFB78103), // 2: Dark Golden Yellow / Ochre (45°)
    Color(0xFF4A148C), // 3: Deep Royal Purple (285°)
    Color(0xFFFF5500), // 4: Tangerine Orange (25°)
    Color.fromARGB(255, 0, 165, 190), // 5: Aqua Cyan (180°)
    Color.fromARGB(255, 231, 0, 135), // 6: Electric Hot Pink (340°)
    Color(0xFF00A859), // 7: Emerald Green (135°)
    Color.fromARGB(255, 158, 108, 92), // 8: Chocolate Brown (20°)
    Color.fromARGB(255, 128, 167, 185), // 9: Ice Slate Silver (200°)
    Color.fromARGB(255, 61, 81, 255), // 10: Midnight Navy Indigo (240°)
    Color(0xFF64DD17), // 11: Neon Lime (95°)
    Color(0xFF00695C), // 12: Seafoam Teal (165°)
    Color(0xFFE65100), // 13: Dark Amber Bronze (30°)
    Color(0xFF7E57C2), // 14: Soft Periwinkle Lavender (260°)
  ];

  static const List<Color> _groupColorsDark = [
    Color(0xFFFF2A4B), // 0: Pure Crimson Red (0°)
    Color(0xFF0099FF), // 1: Bright Electric Sky Blue (215°)
    Color.fromARGB(255, 255, 196, 0), // 2: Dark Amber Yellow (45°)
    Color(0xFFB04DFF), // 3: Bright Royal Purple (285°)
    Color.fromARGB(255, 255, 119, 0), // 4: Tangerine Orange (25°)
    Color.fromARGB(255, 0, 255, 179), // 5: Aqua Cyan (180°)
    Color.fromARGB(255, 255, 0, 221), // 6: Electric Hot Pink (340°)
    Color(0xFF00E676), // 7: Emerald Green (135°)
    Color.fromARGB(255, 170, 123, 106), // 8: Warm Sand Brown (20°)
    Color(0xFF2FA58A), // 9: Luminous Ice White (200°)
    Color(0xFF5570FF), // 10: Bright Cobalt Indigo (240°)
    Color(0xFFAEEA00), // 11: Neon Lime (95°)
    Color.fromARGB(255, 29, 202, 233), // 12: Seafoam Teal (165°)
    Color.fromARGB(255, 255, 214, 125), // 13: Dark Amber Bronze (30°)
    Color(0xFFC9A0FF), // 14: Soft Periwinkle Lavender (260°)
  ];

  static Color getGroupColor(int groupIndex) {
    final list = isDark ? _groupColorsDark : _groupColorsLight;
    return list[groupIndex % list.length];
  }

  // Gradients
  static LinearGradient get primaryGradient => LinearGradient(
        colors: isDark
            ? [const Color(0xFF5D6BE0), const Color(0xFF7C8CFF)]
            : [const Color(0xFF1E88E5), const Color(0xFF42A5F5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get secondaryGradient => LinearGradient(
        colors: isDark
            ? [const Color(0xFF2A3057), const Color(0xFF353C6B)]
            : [const Color(0xFFFFF59D), const Color(0xFFBBDEFB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get bgGradient => LinearGradient(
        colors: isDark
            ? [const Color(0xFF1B1F3B), const Color(0xFF0E1020)]
            : [const Color(0xFFFFF8E1), const Color(0xFFE3F2FD)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get successGradient => LinearGradient(
        colors: isDark
            ? [const Color(0xFF2F9E81), const Color(0xFF45BC9C)]
            : [const Color(0xFF43A047), const Color(0xFF66BB6A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get dangerGradient => LinearGradient(
        colors: isDark
            ? [const Color(0xFFA83A4B), const Color(0xFFC9505F)]
            : [const Color(0xFFE53935), const Color(0xFFEF5350)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
