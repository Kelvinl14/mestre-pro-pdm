import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// Card de estatística exibido no Dashboard.
///
/// Exemplo de uso:
/// ```dart
/// StatCard(
///   icon: Icons.people_outline,
///   iconColor: AppColors.teamAccent,
///   label: 'Equipe',
///   value: '12',
/// )
/// ```
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Ícone ───────────────────────────────────────────────────────
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),

            const SizedBox(height: 12),

            // ── Label uppercase ──────────────────────────────────────────────
            Text(
              label.toUpperCase(),
              style: AppTextStyles.labelSmall,
            ),

            const SizedBox(height: 4),

            // ── Valor ────────────────────────────────────────────────────────
            Text(
              value,
              style: AppTextStyles.displayMedium,
            ),
          ],
        ),
      ),
    );
  }
}
