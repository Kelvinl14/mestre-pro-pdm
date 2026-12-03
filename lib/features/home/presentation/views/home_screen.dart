import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_drawer.dart';
import '../../../../core/ui/components/app_header.dart';
import '../../../../core/ui/components/confirmation_dialog.dart';
import '../../../attendance/presentation/views/attendance_view.dart';
import '../../../dashboard/presentation/views/dashboard_view.dart';
import '../../../projects/presentation/views/projects_view.dart';
import '../../../reports/presentation/views/reports_view.dart';
import '../../../settings/presentation/views/settings_view.dart';
import '../../../workers/presentation/views/workers_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final user = state.user;
        final activeProject = state.data.activeProject;

        final initials = (user != null && user.name.isNotEmpty)
            ? user.name.trim().split(' ').map((p) => p[0]).take(2).join()
            : 'AG';

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: MestreProHeader(
            projectName: activeProject?.name ?? 'Nenhuma Obra Ativa',
            initials: initials,
            userName: user?.name ?? 'Usuário',
            userRole: user?.role ?? 'Mestre de Obra',
            onAvatarTap: () => _showUserBottomSheet(context, cubit, state),
          ),
          drawer: MestreProDrawer(
            currentPage: state.activePage,
            userRole: user?.role ?? 'MASTER',
            onPageSelected: (page) => cubit.setPage(page),
            onLogout: () async {
              final confirm = await ConfirmationDialog.show(
                context: context,
                title: 'Sair do Sistema',
                message: 'Tem certeza que deseja encerrar a sua sessão?',
                confirmLabel: 'Sair',
                isDanger: true,
              );
              if (confirm) {
                cubit.logout();
              }
            },
          ),
          body: _buildPage(state.activePage),
        );
      },
    );
  }

  Widget _buildPage(MestreProPage page) {
    switch (page) {
      case MestreProPage.dashboard:
        return const DashboardView();
      case MestreProPage.projects:
        return const ProjectsView();
      case MestreProPage.workers:
        return const WorkersView();
      case MestreProPage.attendance:
        return const AttendanceView();
      case MestreProPage.reports:
        return const ReportsView();
      case MestreProPage.settings:
        return const SettingsView();
    }
  }

  void _showUserBottomSheet(BuildContext context, AppCubit cubit, AppStateModel state) {
    final user = state.user;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppTextStyles.headlineMedium),
                      const SizedBox(height: 2),
                      Text(
                        user.role == 'MASTER'
                            ? 'Mestre de Obra'
                            : (user.role == 'WORKER' ? 'Funcionário' : 'Administrador'),
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  cubit.logout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Encerrar Sessão', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
