import 'package:flutter/material.dart';

// ══════════════════════════════════════════════════
//  PALETTE  —  Daylight Architectural Studio
// ══════════════════════════════════════════════════

const Color kBg       = Color(0xFFFAFAF9);
const Color kBgNav    = Color(0xFFFFFFFF);
const Color kBgCard   = Color(0xFFFFFFFF);
const Color kBgCard2  = Color(0xFFF5F5F3);
const Color kBgDeep   = Color(0xFFF0F0EC);
const Color kBorder   = Color(0xFFE5E5E0);
const Color kBorderLt = Color(0xFFD0D0C8);

const Color kInk      = Color(0xFF111113);
const Color kInkHov   = Color(0xFF27272A);
const Color kInkMuted = Color(0xFF3F3F46);

const Color kAmber     = Color(0xFFB45309);
const Color kAmberHov  = Color(0xFF92400E);
const Color kAmberDim  = Color(0xFFFEF3C7);
const Color kAmberGlow = Color(0xFFD97706);

const Color kRose    = Color(0xFFDC2626);
const Color kRoseHov = Color(0xFFB91C1C);
const Color kRoseDim = Color(0xFFFEE2E2);

const Color kTeal    = Color(0xFF0F766E);
const Color kTealHov = Color(0xFF115E59);
const Color kTealDim = Color(0xFFCCFBF1);

const Color kText      = Color(0xFF111113);
const Color kTextDim   = Color(0xFF52525B);
const Color kTextMuted = Color(0xFF71717A);

const Color kBtnSec    = Color(0xFFF4F4F1);
const Color kBtnSecHov = Color(0xFFEAEAE5);

// ── Font helpers ──────────────────────────────────
const String kFontSans = 'Segoe UI';
const String kFontMono = 'Segoe UI';
const String kFontCode = 'Consolas';

TextStyle sansStyle({
  double size = 14,
  FontWeight weight = FontWeight.normal,
  Color color = kText,
  double? letterSpacing,
  double? height,
}) =>
    TextStyle(
      fontFamily: kFontSans,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );

TextStyle monoStyle({
  double size = 14,
  FontWeight weight = FontWeight.normal,
  Color color = kText,
}) =>
    TextStyle(fontFamily: kFontMono, fontSize: size, fontWeight: weight, color: color);

TextStyle codeStyle({
  double size = 13,
  FontWeight weight = FontWeight.normal,
  Color color = kText,
  bool tabular = false,
}) =>
    TextStyle(
      fontFamily: kFontCode,
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );

// ── App Theme ─────────────────────────────────────
ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.light(
        surface: kBg,
        primary: kInk,
        secondary: kTeal,
        error: kRose,
      ),
      fontFamily: kFontSans,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: kText, fontFamily: kFontSans),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(kBorderLt),
        trackColor: WidgetStateProperty.all(Colors.transparent),
        thickness: WidgetStateProperty.all(5.0),
        radius: const Radius.circular(3),
      ),
    );
