import 'package:flutter/material.dart';

/// Paleta de cores oficial do MestrePro.
/// Baseada no Figma (slate-900 / orange-600) e no sistema legado Tailwind.
abstract class AppColors {
  // ── Primária ──────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFEA580C);       // orange-600
  static const Color primaryDark = Color(0xFFC2410C);   // orange-700
  static const Color primaryLight = Color(0xFFFFF7ED);  // orange-50
  static const Color primaryBorder = Color(0xFFFFEDD5); // orange-100

  // ── Superfícies ───────────────────────────────────────────────────────────
  /// Fundo de sidebar e headers escuros (slate-900)
  static const Color surfaceDark = Color(0xFF0F172A);
  /// Hover / sub-itens da sidebar (slate-800)
  static const Color surfaceDarkSub = Color(0xFF1E293B);
  /// Fundo geral das telas (slate-50)
  static const Color scaffoldBg = Color(0xFFF8FAFC);
  /// Fundo de cards (branco puro)
  static const Color cardBg = Color(0xFFFFFFFF);

  // ── Bordas ────────────────────────────────────────────────────────────────
  static const Color borderLight = Color(0xFFF1F5F9);   // slate-100
  static const Color borderMedium = Color(0xFFE2E8F0);  // slate-200

  // ── Tipografia ────────────────────────────────────────────────────────────
  static const Color textHeadline = Color(0xFF0F172A);  // slate-900
  static const Color textBody = Color(0xFF334155);      // slate-700
  static const Color textSubtle = Color(0xFF64748B);    // slate-500
  static const Color textMuted = Color(0xFF94A3B8);     // slate-400

  // ── Status de Presença ────────────────────────────────────────────────────
  static const Color statusFull = Color(0xFF10B981);    // emerald-500 — inteira
  static const Color statusHalf = Color(0xFFF59E0B);    // amber-500   — meia
  static const Color statusAbsent = Color(0xFFF43F5E);  // rose-500    — falta

  // ── Acentos de módulos ────────────────────────────────────────────────────
  static const Color teamAccent = Color(0xFF4F46E5);    // indigo-600 — equipe
  static const Color projectAccent = Color(0xFF2563EB); // blue-600   — projetos

  // ── Perigo ────────────────────────────────────────────────────────────────
  static const Color danger = Color(0xFFDC2626);        // red-600 — exclusões
}
