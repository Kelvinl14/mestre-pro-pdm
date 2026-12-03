import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// Placeholder visual para listas ou seções sem conteúdo.
///
/// Exemplo de uso:
/// ```dart
/// EmptyState(
///   icon: Icons.inbox_outlined,
///   title: 'Nenhum registro encontrado',
///   subtitle: 'Adicione o primeiro item para começar.',
/// )
/// ```
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Widget opcional de ação (ex: botão "Adicionar").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.borderMedium,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Ícone grande com opacidade reduzida ────────────────────────────
          Opacity(
            opacity: 0.2,
            child: Icon(
              icon,
              size: 72,
              color: AppColors.textSubtle,
            ),
          ),

          const SizedBox(height: 20),

          // ── Título ──────────────────────────────────────────────────────────
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textBody,
            ),
          ),

          // ── Subtítulo (opcional) ────────────────────────────────────────────
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],

          // ── Ação (opcional) ─────────────────────────────────────────────────
          if (action != null) ...[
            const SizedBox(height: 24),
            action!,
          ],
        ],
      ),
    );
  }
}
