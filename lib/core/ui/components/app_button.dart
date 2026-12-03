import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// Variantes visuais disponíveis para [AppButton].
enum AppButtonVariant { primary, secondary, danger }

/// Botão padronizado do MestrePro.
///
/// Exemplo de uso:
/// ```dart
/// AppButton(
///   label: 'Salvar',
///   onPressed: () {},
///   isLoading: _saving,
///   fullWidth: true,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    final button = ElevatedButton(
      onPressed: effectiveOnPressed,
      style: _resolveStyle(),
      child: isLoading ? _loadingIndicator() : _labelRow(),
    );

    return fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  ButtonStyle _resolveStyle() {
    final Color bg;
    switch (variant) {
      case AppButtonVariant.primary:
        bg = AppColors.primary;
      case AppButtonVariant.secondary:
        bg = AppColors.surfaceDark;
      case AppButtonVariant.danger:
        bg = AppColors.danger;
    }

    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      disabledBackgroundColor: bg.withOpacity(0.6),
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white70,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      elevation: 0,
    );
  }

  Widget _loadingIndicator() {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  Widget _labelRow() {
    if (icon == null) {
      return Text(label, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w700));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
