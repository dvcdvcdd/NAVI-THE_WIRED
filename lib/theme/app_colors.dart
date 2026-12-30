import 'package:flutter/material.dart';

extension ThemeExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg => Theme.of(this).scaffoldBackgroundColor;
  Color get bgSidebar => isDark ? AppColors.darkBgSidebar : AppColors.lightBgSidebar;
  Color get bgPanel => Theme.of(this).colorScheme.surface;
  Color get bgInput => isDark ? AppColors.darkBgInput : AppColors.lightBgInput;
  Color get bgMsgAi => isDark ? AppColors.darkBgMsgAi : AppColors.lightBgMsgAi;
  Color get bgHover => isDark ? AppColors.darkBgHover : AppColors.lightBgHover;
  Color get border => Theme.of(this).dividerColor;
  Color get borderFaint => isDark ? AppColors.darkBorderFaint : AppColors.lightBorderFaint;

  Color get text => isDark ? AppColors.darkText : AppColors.lightText;
  Color get textM => isDark ? AppColors.darkTextM : AppColors.lightTextM;
  Color get textD => isDark ? AppColors.darkTextD : AppColors.lightTextD;
}

/// Copland OS Enterprise / The Wired (Serial Experiments Lain) design tokens.
class AppColors {
  AppColors._();

  // ── Core Copland / Wired Accents ────────────────────────────────
  static const accent    = Color(0xFF7FD8E8); // Copland Marca Ice Cyan
  static const accentDim = Color(0xFF446093); // Copland Iris Blue
  static const accentHi  = Color(0xFFA3F5FA); // Wired Phosphor Cyan
  static const wiredBlue = Color(0xFF628BBB); // Wireframe Blue
  static const deepAzul  = Color(0xFF23275D); // Copland Deep Azul

  static const green  = Color(0xFF4ADE80);
  static const red    = Color(0xFFFF4D6D);
  static const orange = Color(0xFFF5B74F);

  // ── Dark Theme (Copland OS Enterprise — Default) ────────────────
  static const darkBg          = Color(0xFF00000B); // Exact Copland void
  static const darkBgSidebar   = Color(0xFF040816); // NAVI side panel
  static const darkBgPanel     = Color(0xFF081024); // Console surface
  static const darkBgInput     = Color(0xFF0B152D); // Terminal prompt box
  static const darkBgMsgAi     = Color(0xFF060D1E); // Wired transmission row
  static const darkBgHover     = Color(0xFF122042); // Active/hover highlight
  static const darkBorder      = Color(0xFF253D6E); // Crisp 1px Copland line
  static const darkBorderFaint = Color(0xFF13213F); // Subtle grid line
  static const darkText        = Color(0xFFEDF7FF); // Copland Branco
  static const darkTextM       = Color(0xFF8BA8C8); // Cool steel muted
  static const darkTextD       = Color(0xFF4E6B8E); // Dim telemetry text

  // ── Light Theme (Tachibana Clinical Light) ──────────────────────
  static const lightBg          = Color(0xFFF2F6FC);
  static const lightBgSidebar   = Color(0xFFE8EFF9);
  static const lightBgPanel     = Color(0xFFFFFFFF);
  static const lightBgInput     = Color(0xFFFFFFFF);
  static const lightBgMsgAi     = Color(0xFFEBF2FB);
  static const lightBgHover     = Color(0xFFDCE7F7);
  static const lightBorder      = Color(0xFFBBD0EB);
  static const lightBorderFaint = Color(0xFFDCE7F7);
  static const lightText        = Color(0xFF0A1429);
  static const lightTextM       = Color(0xFF334B70);
  static const lightTextD       = Color(0xFF6B85AA);

  // ── Label colours ───────────────────────────────────────────────
  static const uncensored = Color(0xFFFF4D6D);
  static const standard   = Color(0xFF7FD8E8);
  static const custom     = Color(0xFF4ADE80);

  // ── Gradients ───────────────────────────────────────────────────
  static const accentGradient = LinearGradient(
    colors: [deepAzul, accentDim, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
