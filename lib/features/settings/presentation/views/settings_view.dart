import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_text_field.dart';
import '../../../../core/ui/components/confirmation_dialog.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _activeTab = 'WORKER'; // 'WORKER' ou 'PROJECT'
  bool _isFormOpen = false;

  final _labelController = TextEditingController();
  String _selectedType = 'text'; // 'text', 'number', 'date', 'select'
  bool _isRequired = false;

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _openAddForm() {
    setState(() {
      _labelController.clear();
      _selectedType = 'text';
      _isRequired = false;
      _isFormOpen = true;
    });
  }

  void _cancelForm() {
    setState(() {
      _isFormOpen = false;
    });
  }

  void _saveField() {
    final label = _labelController.text.trim();
    if (label.isEmpty) return;

    final cubit = context.read<AppCubit>();
    cubit.addCustomField(
      label: label,
      entity: _activeTab,
      type: _selectedType,
      required: _isRequired,
    );

    _cancelForm();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final allDefinitions = state.data.fieldDefinitions;
        final currentDefinitions =
            allDefinitions.where((d) => d.entity == _activeTab).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Título & Subtítulo ─────────────────────────────────────────
              Text('Configurações do Sistema',
                  style: AppTextStyles.displayLarge),
              const SizedBox(height: 4),
              Text(
                'Personalize os dados capturados em cada módulo.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSubtle),
              ),
              const SizedBox(height: 20),

              // ── Toggle de Entidade (Funcionários vs Obras) ──────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _entityTab('Funcionários', 'WORKER'),
                    _entityTab('Obras', 'PROJECT'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Botão + Novo Campo ─────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openAddForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                    shadowColor: AppColors.primary.withOpacity(0.3),
                  ),
                  icon: const Icon(LucideIcons.plus, size: 20),
                  label: Text(
                    'Novo Campo',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Formulário "Configurar Campo" ──────────────────────────────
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
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Configurar Campo',
                          style: AppTextStyles.headlineMedium),
                      const SizedBox(height: 16),

                      AppTextField(
                        label: 'Rótulo / Nome',
                        hintText: 'Ex: CPF, Telefone...',
                        controller: _labelController,
                      ),
                      const SizedBox(height: 14),

                      Text('TIPO DE DADO', style: AppTextStyles.labelSmall),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderMedium),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedType,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                  value: 'text', child: Text('Texto')),
                              DropdownMenuItem(
                                  value: 'number', child: Text('Número')),
                              DropdownMenuItem(
                                  value: 'date', child: Text('Data')),
                              DropdownMenuItem(
                                  value: 'select', child: Text('Seleção')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedType = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Checkbox Obrigatório
                      Row(
                        children: [
                          Checkbox(
                            value: _isRequired,
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setState(() => _isRequired = val ?? false);
                            },
                          ),
                          Text('Obrigatório', style: AppTextStyles.bodyMedium),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _cancelForm,
                            child: Text(
                              'Cancelar',
                              style: AppTextStyles.bodyLarge
                                  .copyWith(color: AppColors.textMuted),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saveField,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceDark,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 14),
                            ),
                            child: Text(
                              'Adicionar',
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

              // ── Card "Campos Ativos" ───────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Header do card com chip de contagem
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      color: AppColors.scaffoldBg,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Campos Ativos',
                              style: AppTextStyles.headlineSmall),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.borderMedium,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${currentDefinitions.length} DEFINIDOS',
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 9,
                                color: AppColors.textBody,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (currentDefinitions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'Nenhum campo personalizado configurado.',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textMuted),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: currentDefinitions.length,
                        separatorBuilder: (_, __) => const Divider(
                            color: AppColors.borderLight, height: 1),
                        itemBuilder: (context, index) {
                          final def = currentDefinitions[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                // Ícone do tipo
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: AppColors.borderLight),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(_typeIcon(def.type),
                                      size: 18, color: AppColors.textSubtle),
                                ),
                                const SizedBox(width: 14),

                                // Rótulo e Badges
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        def.label,
                                        style: AppTextStyles.bodyLarge.copyWith(
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Text(
                                            def.type.toUpperCase(),
                                            style: AppTextStyles.labelSmall
                                                .copyWith(
                                              fontSize: 9,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          if (def.required) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              'OBRIGATÓRIO',
                                              style: AppTextStyles.labelSmall
                                                  .copyWith(
                                                fontSize: 9,
                                                color: AppColors.danger,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Botão Excluir
                                IconButton(
                                  icon: const Icon(LucideIcons.trash2,
                                      size: 18, color: AppColors.textMuted),
                                  onPressed: () async {
                                    final confirm =
                                        await ConfirmationDialog.show(
                                      context: context,
                                      title: 'Excluir Campo',
                                      message:
                                          'Tem certeza? Isso excluirá todos os dados preenchidos no campo "${def.label}" em todos os registros.',
                                      confirmLabel: 'Excluir',
                                      isDanger: true,
                                    );
                                    if (confirm) {
                                      cubit.removeCustomField(def.id);
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _entityTab(String label, String entity) {
    final isSelected = _activeTab == entity;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = entity),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.textHeadline : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'number':
        return LucideIcons.hash;
      case 'date':
        return LucideIcons.calendar;
      case 'select':
        return LucideIcons.listChecks;
      default:
        return LucideIcons.type;
    }
  }
}
