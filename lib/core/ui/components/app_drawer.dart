import 'package:flutter/material.dart';
// import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

enum MestreProPage {
  dashboard,
  projects,
  workers,
  attendance,
  reports,
  settings,
}

class MestreProDrawer extends StatelessWidget {
  const MestreProDrawer({
    super.key,
    required this.currentPage,
    required this.onPageSelected,
    required this.onLogout,
    this.userRole = 'MASTER',
  });

  final MestreProPage currentPage;
  final ValueChanged<MestreProPage> onPageSelected;
  final VoidCallback onLogout;
  final String userRole;

  @override
  Widget build(BuildContext context) {
    final navItems = [
      _NavItem(
        page: MestreProPage.dashboard,
        label: 'Painel',
        icon: LucideIcons.layoutDashboard,
        visible: userRole != 'WORKER',
      ),
      _NavItem(
        page: MestreProPage.projects,
        label: 'Obras',
        icon: LucideIcons.construction,
        visible: userRole == 'MASTER',
      ),
      _NavItem(
        page: MestreProPage.workers,
        label: 'Equipe',
        icon: LucideIcons.users,
        visible: userRole == 'MASTER',
      ),
      _NavItem(
        page: MestreProPage.attendance,
        label: 'Livro de Ponto',
        icon: LucideIcons.calendar,
        visible: true,
      ),
      _NavItem(
        page: MestreProPage.reports,
        label: 'Relatórios',
        icon: LucideIcons.fileText,
        visible: true,
      ),
      _NavItem(
        page: MestreProPage.settings,
        label: 'Configurações',
        icon: LucideIcons.settings,
        visible: userRole == 'MASTER',
      ),
    ].where((item) => item.visible).toList();

    return Drawer(
      backgroundColor: AppColors.surfaceDark,
      child: SafeArea(
        child: Column(
          children: [
            // ── Header do Drawer ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.hardHat,
                          color: AppColors.primary, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        'MestrePro',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x,
                        color: Colors.white, size: 22),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.surfaceDarkSub, height: 1),

            const SizedBox(height: 12),

            // ── Lista de Navegação ───────────────────────────────────────────
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: navItems.map((item) {
                  final isSelected = currentPage == item.page;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        onPageSelected(item.page);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textMuted,
                              size: 20,
                            ),
                            const SizedBox(width: 14),
                            Text(
                              item.label,
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textMuted,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // ── Botão Sair ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: InkWell(
                onTap: onLogout,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.chevronLeft,
                          color: AppColors.textMuted, size: 20),
                      const SizedBox(width: 14),
                      Text(
                        'Sair',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.page,
    required this.label,
    required this.icon,
    this.visible = true,
  });

  final MestreProPage page;
  final String label;
  final IconData icon;
  final bool visible;
}
