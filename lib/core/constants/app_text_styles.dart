import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Estilos tipográficos globais do MestrePro.
/// Fonte base: Inter (via Google Fonts).
abstract class AppTextStyles {
  // ── Display ───────────────────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: AppColors.textHeadline,
      );

  static TextStyle get displayMedium => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: AppColors.textHeadline,
      );

  static TextStyle get displaySmall => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: AppColors.textHeadline,
      );

  // ── Headline ──────────────────────────────────────────────────────────────
  static TextStyle get headlineMedium => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textHeadline,
      );

  static TextStyle get headlineSmall => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textHeadline,
      );

  // ── Body ──────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textBody,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textBody,
      );

  // ── Label ─────────────────────────────────────────────────────────────────
  /// Rótulo compacto: uppercase, 10 px, espaçamento de letras aumentado.
  static TextStyle get labelSmall => GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
        color: AppColors.textMuted,
      ).copyWith(
        // Uppercase é aplicado no widget via `text.toUpperCase()` ou
        // TextCapitalization — o estilo apenas define as métricas.
      );

  // ── Dinheiro ──────────────────────────────────────────────────────────────
  /// Para exibição de valores monetários (ex: R$ 1.234,56).
  static TextStyle get moneyLarge => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: AppColors.textHeadline,
      );
}
