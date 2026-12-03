import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_text_field.dart';
import '../../../../core/ui/components/confirmation_dialog.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/payment_type.dart';
import '../../domain/models/worker.dart';

class WorkersView extends StatefulWidget {
  const WorkersView({super.key});

  @override
  State<WorkersView> createState() => _WorkersViewState();
}

class _WorkersViewState extends State<WorkersView> {
  bool _isFormOpen = false;
  Worker? _editingWorker;

  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _baseValueController = TextEditingController();
  PaymentType _selectedPaymentType = PaymentType.daily;
  final Map<String, TextEditingController> _customFieldControllers = {};

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _baseValueController.dispose();
    for (final c in _customFieldControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _openAddForm() {
    setState(() {
      _editingWorker = null;
      _nameController.clear();
      _roleController.clear();
      _baseValueController.clear();
      _selectedPaymentType = PaymentType.daily;
      _isFormOpen = true;
    });
  }

  void _openEditForm(Worker worker, List fieldValues) {
    setState(() {
      _editingWorker = worker;
      _nameController.text = worker.name;
      _roleController.text = worker.role;
      _baseValueController.text = worker.baseValue.toStringAsFixed(2);
      _selectedPaymentType = PaymentType.fromString(worker.paymentType);

      for (final fv in fieldValues) {
        if (fv.entityId == worker.id) {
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
      _editingWorker = null;
    });
  }

  void _saveWorker() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final role = _roleController.text.trim();
    final baseValue =
        double.tryParse(_baseValueController.text.replaceAll(',', '.')) ?? 0.0;

    final customValues = <String, String>{};
    for (final entry in _customFieldControllers.entries) {
      customValues[entry.key] = entry.value.text.trim();
    }

    final cubit = context.read<AppCubit>();
    if (_editingWorker == null) {
      cubit.addWorker(
        name: name,
        role: role.isNotEmpty ? role : 'Operacional',
        paymentType: _selectedPaymentType.label,
        baseValue: baseValue,
        customValues: customValues,
      );
    } else {
      final updated = _editingWorker!.copyWith(
        name: name,
        role: role,
        paymentType: _selectedPaymentType.label,
        baseValue: baseValue,
      );
      cubit.editWorker(worker: updated, customValues: customValues);
    }

    _cancelForm();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final workers = state.data.workers;
        final workerDefinitions = state.data.fieldDefinitions
            .where((d) => d.entity == 'WORKER')
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Cabeçalho: Título + Botão Novo Colaborador ──────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Equipe', style: AppTextStyles.displayLarge),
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
                      'Novo Colaborador',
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
                    border: Border.all(
                        color: AppColors.teamAccent.withOpacity(0.3)),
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
                        _editingWorker == null
                            ? 'Cadastro de Colaborador'
                            : 'Editar Colaborador',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 18),

                      AppTextField(
                        label: 'Nome Completo',
                        hintText: 'Nome do colaborador',
                        controller: _nameController,
                      ),
                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Função',
                        hintText: 'Ex: Pedreiro, Arquiteto, Servente',
                        controller: _roleController,
                      ),
                      const SizedBox(height: 14),

                      // Tipo de Acordo
                      Text('TIPO DE ACORDO', style: AppTextStyles.labelSmall),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderMedium),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<PaymentType>(
                            value: _selectedPaymentType,
                            isExpanded: true,
                            items: PaymentType.values.map((type) {
                              return DropdownMenuItem(
                                value: type,
                                child: Text(type.label,
                                    style: AppTextStyles.bodyLarge),
                              );
                            }).toList(),
                            onChanged: (newVal) {
                              if (newVal != null) {
                                setState(() => _selectedPaymentType = newVal);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Valor Base (R\$)',
                        hintText: '0.00',
                        controller: _baseValueController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                      const SizedBox(height: 14),

                      // Campos Customizados de Trabalhador
                      ...workerDefinitions.map((def) {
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
                              'Cancelar',
                              style: AppTextStyles.bodyLarge
                                  .copyWith(color: AppColors.textMuted),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saveWorker,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.teamAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 14),
                            ),
                            child: Text(
                              _editingWorker == null ? 'Cadastrar' : 'Salvar',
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

              // ── Tabela / Lista de Colaboradores ─────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Cabeçalho da Tabela
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      color: AppColors.scaffoldBg,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text('COLABORADOR',
                                style: AppTextStyles.labelSmall),
                          ),
                          Expanded(
                            flex: 2,
                            child:
                                Text('CARGO', style: AppTextStyles.labelSmall),
                          ),
                          Text('PAG.', style: AppTextStyles.labelSmall),
                        ],
                      ),
                    ),

                    if (workers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'Nenhum colaborador cadastrado.',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textMuted),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: workers.length,
                        separatorBuilder: (_, __) => const Divider(
                            color: AppColors.borderLight, height: 1),
                        itemBuilder: (context, index) {
                          final w = workers[index];
                          final initial =
                              w.name.isNotEmpty ? w.name[0].toUpperCase() : '?';

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                // Avatar com inicial
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.teamAccent.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initial,
                                    style: AppTextStyles.headlineSmall.copyWith(
                                      color: AppColors.teamAccent,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Nome e Data
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.name,
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Desde ${DateFormatter.toUS(w.createdAt.toIso8601String())}',
                                        style:
                                            AppTextStyles.labelSmall.copyWith(
                                          fontSize: 9,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Cargo e Valor
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.role,
                                        style:
                                            AppTextStyles.bodyMedium.copyWith(
                                          color: AppColors.textBody,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.formatCompact(
                                            w.baseValue),
                                        style:
                                            AppTextStyles.bodyMedium.copyWith(
                                          fontSize: 11,
                                          color: AppColors.textSubtle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Status Dot + Ações
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: w.isActive
                                            ? AppColors.statusFull
                                            : AppColors.textMuted,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(LucideIcons.edit2,
                                          size: 16, color: AppColors.textMuted),
                                      onPressed: () => _openEditForm(
                                          w, state.data.fieldValues),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                    ),
                                    IconButton(
                                      icon: const Icon(LucideIcons.trash2,
                                          size: 16, color: AppColors.danger),
                                      onPressed: () async {
                                        final confirm =
                                            await ConfirmationDialog.show(
                                          context: context,
                                          title: 'Excluir Colaborador',
                                          message:
                                              'Tem certeza que deseja remover ${w.name}?',
                                          confirmLabel: 'Excluir',
                                          isDanger: true,
                                        );
                                        if (confirm) {
                                          cubit.deleteWorker(w.id);
                                        }
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                    ),
                                  ],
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
}
