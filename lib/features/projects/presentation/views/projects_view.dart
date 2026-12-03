import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_text_field.dart';
import '../../../../core/ui/components/confirmation_dialog.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/models/project.dart';

class ProjectsView extends StatefulWidget {
  const ProjectsView({super.key});

  @override
  State<ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<ProjectsView> {
  bool _isFormOpen = false;
  Project? _editingProject;

  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _responsibleController = TextEditingController();
  final _startDateController = TextEditingController();
  final Map<String, TextEditingController> _customFieldControllers = {};

  @override
  void initState() {
    super.initState();
    _startDateController.text = DateFormatter.todayISO();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _responsibleController.dispose();
    _startDateController.dispose();
    for (final c in _customFieldControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _openAddForm() {
    setState(() {
      _editingProject = null;
      _nameController.clear();
      _locationController.clear();
      _responsibleController.clear();
      _startDateController.text = DateFormatter.todayISO();
      _isFormOpen = true;
    });
  }

  void _openEditForm(Project project, List fieldValues) {
    setState(() {
      _editingProject = project;
      _nameController.text = project.name;
      _locationController.text = project.location;
      _responsibleController.text = project.responsible;
      _startDateController.text = project.startDate;

      // Preenche campos customizados
      for (final fv in fieldValues) {
        if (fv.entityId == project.id) {
          _customFieldControllers
              .putIfAbsent(
                fv.fieldId,
                () => TextEditingController(),
              )
              .text = fv.value;
        }
      }

      _isFormOpen = true;
    });
  }

  void _cancelForm() {
    setState(() {
      _isFormOpen = false;
      _editingProject = null;
    });
  }

  void _saveProject() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final location = _locationController.text.trim();
    final responsible = _responsibleController.text.trim();
    final startDate = _startDateController.text.trim();

    final customValues = <String, String>{};
    for (final entry in _customFieldControllers.entries) {
      customValues[entry.key] = entry.value.text.trim();
    }

    final cubit = context.read<AppCubit>();
    if (_editingProject == null) {
      cubit.addProject(
        name: name,
        location: location,
        responsible: responsible,
        startDate: startDate,
        customValues: customValues,
      );
    } else {
      final updated = _editingProject!.copyWith(
        name: name,
        location: location,
        responsible: responsible,
        startDate: startDate,
      );
      cubit.editProject(project: updated, customValues: customValues);
    }

    _cancelForm();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final projects = state.data.projects;
        final activeId = state.data.activeProjectId;
        final projectDefinitions = state.data.fieldDefinitions
            .where((d) => d.entity == 'PROJECT')
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Cabeçalho: Título + Botão Nova Obra ─────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Obras', style: AppTextStyles.displayLarge),
                  ElevatedButton.icon(
                    onPressed: _openAddForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      shadowColor: AppColors.primary.withOpacity(0.3),
                    ),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: Text(
                      'Nova Obra',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Formulário Expansível ──────────────────────────────────────
              if (_isFormOpen) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.primaryBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingProject == null
                            ? 'Novo Empreendimento'
                            : 'Editar Empreendimento',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 18),

                      AppTextField(
                        label: 'Nome do Projeto',
                        hintText: 'Ex: Residencial Alvorada',
                        controller: _nameController,
                      ),
                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Endereço / Localização',
                        hintText: 'Bairro, Cidade',
                        controller: _locationController,
                      ),
                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Mestre Responsável',
                        hintText: 'Nome do Mestre',
                        controller: _responsibleController,
                      ),
                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Data de Início',
                        hintText: 'YYYY-MM-DD',
                        controller: _startDateController,
                      ),
                      const SizedBox(height: 14),

                      // Campos Customizados de Projeto
                      ...projectDefinitions.map((def) {
                        final controller = _customFieldControllers.putIfAbsent(
                          def.id,
                          () => TextEditingController(),
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: AppTextField(
                            label: def.label,
                            controller: controller,
                          ),
                        );
                      }),

                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _cancelForm,
                            child: Text(
                              'Descartar',
                              style: AppTextStyles.bodyLarge
                                  .copyWith(color: AppColors.textMuted),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saveProject,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceDark,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                            ),
                            child: Text(
                              _editingProject == null
                                  ? 'Salvar Projeto'
                                  : 'Atualizar Projeto',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Lista de Projetos ──────────────────────────────────────────
              if (projects.isEmpty && !_isFormOpen)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(LucideIcons.construction,
                          size: 48,
                          color: AppColors.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      Text(
                        'Nenhuma obra cadastrada.',
                        style: AppTextStyles.headlineSmall
                            .copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                )
              else
                ...projects.map((p) {
                  final isActive = activeId == p.id;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primaryLight : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isActive
                            ? AppColors.primary
                            : AppColors.borderLight,
                        width: isActive ? 1.5 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Linha Superior: Nome + Badge Ativa
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style:
                                        AppTextStyles.headlineMedium.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: isActive
                                          ? AppColors.primaryDark
                                          : AppColors.textHeadline,
                                    ),
                                  ),
                                  if (p.location.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      p.location,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textSubtle,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (isActive)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(LucideIcons.check,
                                    color: Colors.white, size: 16),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Início e Responsável
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('INÍCIO', style: AppTextStyles.labelSmall),
                            Text(
                              DateFormatter.toUS(p.startDate),
                              style: AppTextStyles.bodyLarge
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('RESPONSÁVEL',
                                style: AppTextStyles.labelSmall),
                            Text(
                              p.responsible.isNotEmpty
                                  ? p.responsible
                                  : 'Não informado',
                              style: AppTextStyles.bodyLarge
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Botão de Foco / Ativação
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: isActive
                                ? null
                                : () => cubit.setActiveProject(p.id),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isActive
                                  ? Colors.white
                                  : AppColors.surfaceDark,
                              side: BorderSide(
                                color: isActive
                                    ? AppColors.primaryBorder
                                    : Colors.transparent,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              isActive ? 'Projeto em Foco' : 'Ativar Obra',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color:
                                    isActive ? AppColors.primary : Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Ações Editar e Excluir
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _openEditForm(p, state.data.fieldValues),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: AppColors.borderMedium),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                                child: Text('Editar',
                                    style: AppTextStyles.bodyMedium
                                        .copyWith(fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final confirm = await ConfirmationDialog.show(
                                    context: context,
                                    title: 'Excluir Obra',
                                    message:
                                        'Tem certeza que deseja excluir o projeto "${p.name}"? Todos os registros associados serão removidos.',
                                    confirmLabel: 'Excluir',
                                    isDanger: true,
                                  );
                                  if (confirm) {
                                    cubit.deleteProject(p.id);
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  side:
                                      const BorderSide(color: AppColors.danger),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                                child: Text('Excluir',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.danger,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
