import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_drawer.dart';
import '../../../../core/ui/components/stat_card.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final activeProject = state.data.activeProject;
        final totalWorkers = state.data.workers.length;
        final totalProjects = state.data.projects.length;

        // Registros da obra ativa
        final projectAttendance = activeProject != null
            ? state.data.attendance
                .where((a) => a.projectId == activeProject.id)
                .toList()
            : [];
        final totalExpense = projectAttendance.fold<double>(
            0, (sum, a) => sum + (a.valueEarned as double));

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Título & Subtítulo ─────────────────────────────────────────
              Text('Painel de Controle', style: AppTextStyles.displayLarge),
              const SizedBox(height: 4),
              Text(
                'Gestão em tempo real do canteiro de obras.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSubtle,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),

              // ── 4 StatCards ────────────────────────────────────────────────
              StatCard(
                icon: LucideIcons.construction,
                iconColor: AppColors.projectAccent,
                label: 'Obras',
                value: totalProjects.toString(),
                onTap: () => cubit.setPage(MestreProPage.projects),
              ),
              const SizedBox(height: 12),

              StatCard(
                icon: LucideIcons.users,
                iconColor: AppColors.teamAccent,
                label: 'Equipe',
                value: totalWorkers.toString(),
                onTap: () => cubit.setPage(MestreProPage.workers),
              ),
              const SizedBox(height: 12),

              StatCard(
                icon: LucideIcons.calendar,
                iconColor: AppColors.statusHalf,
                label: 'Registros',
                value: projectAttendance.length.toString(),
                onTap: () => cubit.setPage(MestreProPage.attendance),
              ),
              const SizedBox(height: 12),

              StatCard(
                icon: LucideIcons.dollarSign,
                iconColor: AppColors.statusFull,
                label: 'Custo Total',
                value: CurrencyFormatter.format(totalExpense),
              ),
              const SizedBox(height: 24),

              // ── Ações Rápidas ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.list,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Ações Rápidas',
                          style: AppTextStyles.headlineMedium
                              .copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _actionButton(
                      context,
                      label: 'Lançar Ponto',
                      icon: LucideIcons.calendar,
                      iconColor: AppColors.primary,
                      onTap: () => cubit.setPage(MestreProPage.attendance),
                    ),
                    const SizedBox(height: 10),
                    _actionButton(
                      context,
                      label: 'Equipe',
                      icon: LucideIcons.users,
                      iconColor: AppColors.teamAccent,
                      onTap: () => cubit.setPage(MestreProPage.workers),
                    ),
                    const SizedBox(height: 10),
                    _actionButton(
                      context,
                      label: 'Relatórios',
                      icon: LucideIcons.fileText,
                      iconColor: AppColors.statusFull,
                      onTap: () => cubit.setPage(MestreProPage.reports),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Obra Ativa ─────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Obra Ativa',
                        style: AppTextStyles.headlineMedium
                            .copyWith(fontSize: 18)),
                    const SizedBox(height: 16),
                    if (activeProject != null) ...[
                      // Banner laranja da obra ativa
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryBorder,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeProject.name,
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.checkCircle2,
                                  color: AppColors.primary,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'ATIVA DESDE ${DateFormatter.toUS(activeProject.startDate)}',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Detalhes: Local e Mestre Responsável
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(LucideIcons.mapPin,
                                size: 16, color: AppColors.textSubtle),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('LOCAL', style: AppTextStyles.labelSmall),
                              Text(
                                activeProject.location.isNotEmpty
                                    ? activeProject.location
                                    : 'Não informado',
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(LucideIcons.user,
                                size: 16, color: AppColors.textSubtle),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MESTRE RESPONSÁVEL',
                                  style: AppTextStyles.labelSmall),
                              Text(
                                activeProject.responsible.isNotEmpty
                                    ? activeProject.responsible
                                    : 'Não informado',
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ] else ...[
                      // Placeholder sem obra ativa
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            Icon(LucideIcons.search,
                                size: 40,
                                color: AppColors.textMuted.withOpacity(0.5)),
                            const SizedBox(height: 8),
                            Text(
                              'Selecione uma obra no menu Obras',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(LucideIcons.chevronRight,
                color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }
}
