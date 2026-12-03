import 'package:flutter/material.dart';
// import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// Cabeçalho padrão de telas do MestrePro, idêntico ao Figma.
///
/// Exibe botão de menu hambúrguer para abrir a sidebar/drawer,
/// título da obra ativa selecionada ("OBRA SELECIONADA"),
/// e avatar com iniciais do usuário à direita.
class MestreProHeader extends StatelessWidget implements PreferredSizeWidget {
  const MestreProHeader({
    super.key,
    required this.projectName,
    this.initials = 'AG',
    this.userName = 'Usuário',
    this.userRole = 'Mestre de Obra',
    this.onAvatarTap,
    this.onMenuTap,
  });

  final String projectName;
  final String initials;
  final String userName;
  final String userRole;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onMenuTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: true,
      bottom: false,
      child: Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderMedium, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      //child: SafeArea(
      //  top: true,
      //  bottom: false,
        child: Row(
          children: [
            // ── Menu hambúrguer ──────────────────────────────────────────────
            IconButton(
              icon: const Icon(LucideIcons.menu,
                  color: AppColors.textBody, size: 22),
              onPressed: onMenuTap ?? () => Scaffold.of(context).openDrawer(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
            const SizedBox(width: 8),

            // ── Obra Selecionada ─────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'OBRA SELECIONADA',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    projectName.isNotEmpty ? projectName : 'Nenhuma Obra Ativa',
                    style: AppTextStyles.headlineSmall.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHeadline,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ── Avatar com Iniciais ──────────────────────────────────────────
            GestureDetector(
              onTap: onAvatarTap,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.primaryBorder, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.toUpperCase(),
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      )
    );
  }
}
