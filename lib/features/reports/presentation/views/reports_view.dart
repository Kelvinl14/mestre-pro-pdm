import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../projects/domain/models/project.dart';
import '../../data/services/report_export_service.dart';

enum ReportType { financial, frequency }

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  ReportType _reportType = ReportType.financial;
  String? _selectedProjectId;
  final List<String> _selectedCustomFieldIds = [];
  int _referenceMonth = DateTime.now().month - 1; // 0..11
  int _referenceYear = DateTime.now().year;
  bool _isFilled = true;
  bool _isGenerating = false;

  final _months = const [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro'
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final projects = state.data.projects;
        final workers = state.data.workers;
        final attendance = state.data.attendance;
        final workerDefinitions = state.data.fieldDefinitions
            .where((d) => d.entity == 'WORKER')
            .toList();
        final fieldValues = state.data.fieldValues;

        _selectedProjectId ??= state.data.activeProjectId ??
            (projects.isNotEmpty ? projects.first.id : null);

        final Project? selectedProject =
            projects.where((p) => p.id == _selectedProjectId).firstOrNull ??
                projects.firstOrNull;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Título & Subtítulo ─────────────────────────────────────────
              Text('Relatórios', style: AppTextStyles.displayLarge),
              const SizedBox(height: 4),
              Text(
                'Documentos oficiais para gestão de pagamentos e frequência.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSubtle),
              ),
              const SizedBox(height: 24),

              // ── Card 1: Configurar Relatório ───────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.settings,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Configurar Relatório',
                          style: AppTextStyles.headlineSmall
                              .copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Tipo de Documento
                    Text('TIPO DE DOCUMENTO', style: AppTextStyles.labelSmall),
                    const SizedBox(height: 8),

                    _docTypeButton(
                      label: 'Financeiro da Obra',
                      icon: LucideIcons.dollarSign,
                      isSelected: _reportType == ReportType.financial,
                      onTap: () =>
                          setState(() => _reportType = ReportType.financial),
                    ),
                    const SizedBox(height: 8),

                    _docTypeButton(
                      label: 'Frequência Mensal',
                      icon: LucideIcons.clock,
                      isSelected: _reportType == ReportType.frequency,
                      onTap: () =>
                          setState(() => _reportType = ReportType.frequency),
                    ),
                    const SizedBox(height: 18),

                    // Obra Alvo
                    Text('OBRA ALVO', style: AppTextStyles.labelSmall),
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
                          value: _selectedProjectId,
                          isExpanded: true,
                          hint: const Text('Selecione a Obra...'),
                          items: projects.map((p) {
                            return DropdownMenuItem(
                              value: p.id,
                              child: Text(
                                p.name,
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            );
                          }).toList(),
                          onChanged: (newId) {
                            if (newId != null) {
                              setState(() => _selectedProjectId = newId);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Parâmetros Específicos do Tipo
                    if (_reportType == ReportType.financial) ...[
                      Text('COLUNAS CUSTOMIZADAS (PDF)',
                          style: AppTextStyles.labelSmall),
                      const SizedBox(height: 8),
                      if (workerDefinitions.isEmpty)
                        Text(
                          'Nenhum campo personalizado configurado.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textMuted,
                          ),
                        )
                      else
                        ...workerDefinitions.map((def) {
                          final isChecked =
                              _selectedCustomFieldIds.contains(def.id);
                          return InkWell(
                            onTap: () {
                              setState(() {
                                if (isChecked) {
                                  _selectedCustomFieldIds.remove(def.id);
                                } else {
                                  _selectedCustomFieldIds.add(def.id);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: isChecked,
                                    activeColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedCustomFieldIds.add(def.id);
                                        } else {
                                          _selectedCustomFieldIds
                                              .remove(def.id);
                                        }
                                      });
                                    },
                                  ),
                                  Text(
                                    def.label,
                                    style: AppTextStyles.bodyMedium
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ] else ...[
                      // Mês e Ano
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('MÊS', style: AppTextStyles.labelSmall),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.borderMedium),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: _referenceMonth,
                                      isExpanded: true,
                                      items: List.generate(12, (i) {
                                        return DropdownMenuItem(
                                          value: i,
                                          child: Text(
                                            _months[i],
                                            style: AppTextStyles.bodyMedium
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                        );
                                      }),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _referenceMonth = val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ANO', style: AppTextStyles.labelSmall),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.borderMedium),
                                  ),
                                  child: TextFormField(
                                    initialValue: _referenceYear.toString(),
                                    keyboardType: TextInputType.number,
                                    style: AppTextStyles.bodyLarge
                                        .copyWith(fontWeight: FontWeight.w700),
                                    decoration: const InputDecoration(
                                        border: InputBorder.none),
                                    onChanged: (val) {
                                      final parsed = int.tryParse(val);
                                      if (parsed != null)
                                        _referenceYear = parsed;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Modo de Preenchimento: Vazio vs Preenchido
                      Text('MODO DE PREENCHIMENTO',
                          style: AppTextStyles.labelSmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _isFilled = false),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: !_isFilled
                                    ? Colors.white
                                    : Colors.transparent,
                                side: BorderSide(
                                  color: !_isFilled
                                      ? AppColors.primary
                                      : AppColors.borderMedium,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: Text(
                                'Vazio',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: !_isFilled
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _isFilled = true),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _isFilled
                                    ? Colors.white
                                    : Colors.transparent,
                                side: BorderSide(
                                  color: _isFilled
                                      ? AppColors.primary
                                      : AppColors.borderMedium,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: Text(
                                'Preenchido',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: _isFilled
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Card 2: Ação de Geração de Documentos ──────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(LucideIcons.fileText,
                          color: AppColors.primary, size: 40),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      _reportType == ReportType.financial
                          ? 'Gerar Relatório Financeiro'
                          : 'Gerar Lista de Frequência',
                      style: AppTextStyles.displaySmall.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      _reportType == ReportType.financial
                          ? 'Consolidado de diárias e valores a pagar para os trabalhadores da obra.'
                          : 'Documento administrativo para controle de presença mensal (Landscape).',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSubtle),
                    ),
                    const SizedBox(height: 28),

                    // Botões de Ação
                    if (_isGenerating)
                      const CircularProgressIndicator(color: AppColors.primary)
                    else ...[
                      // Botão GERAR PDF
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: selectedProject == null
                              ? null
                              : () async {
                                  setState(() => _isGenerating = true);
                                  try {
                                    if (_reportType == ReportType.financial) {
                                      await ReportExportService
                                          .exportFinancialPDF(
                                        project: selectedProject,
                                        workers: workers,
                                        attendance: attendance,
                                        definitions: workerDefinitions,
                                        fieldValues: fieldValues,
                                        selectedFieldIds:
                                            _selectedCustomFieldIds,
                                      );
                                    } else {
                                      await ReportExportService
                                          .exportFrequencyPDF(
                                        project: selectedProject,
                                        workers: workers,
                                        attendance: attendance,
                                        month: _referenceMonth,
                                        year: _referenceYear,
                                        isFilled: _isFilled,
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content:
                                              Text('Falha ao exportar: $e'),
                                          backgroundColor: AppColors.danger,
                                        ),
                                      );
                                    }
                                  } finally {
                                    setState(() => _isGenerating = false);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFE11D48), // Rose red do Figma
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 3,
                          ),
                          icon: const Icon(LucideIcons.download, size: 22),
                          label: Text(
                            'GERAR PDF',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ),

                      if (_reportType == ReportType.financial) ...[
                        const SizedBox(height: 12),
                        // Botão EXCEL
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: selectedProject == null
                                ? null
                                : () async {
                                    setState(() => _isGenerating = true);
                                    try {
                                      await ReportExportService
                                          .exportFinancialExcel(
                                        project: selectedProject,
                                        workers: workers,
                                        attendance: attendance,
                                        definitions: workerDefinitions,
                                        fieldValues: fieldValues,
                                        selectedFieldIds:
                                            _selectedCustomFieldIds,
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Falha ao exportar Excel: $e'),
                                            backgroundColor: AppColors.danger,
                                          ),
                                        );
                                      }
                                    } finally {
                                      setState(() => _isGenerating = false);
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(
                                  0xFF059669), // Emerald green do Figma
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 3,
                            ),
                            icon: const Icon(LucideIcons.save, size: 22),
                            label: Text(
                              'EXCEL',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],

                    if (selectedProject == null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Atenção: Selecione uma Obra',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _docTypeButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textHeadline,
              ),
            ),
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.white : AppColors.textSubtle,
            ),
          ],
        ),
      ),
    );
  }
}
