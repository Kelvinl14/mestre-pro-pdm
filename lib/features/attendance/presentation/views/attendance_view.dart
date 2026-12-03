import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/attendance_type.dart';
import '../../domain/models/attendance.dart';
import '../../../workers/domain/models/worker.dart';

enum AttendanceViewMode { date, worker }

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key});

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  AttendanceViewMode _viewMode = AttendanceViewMode.date;
  String _selectedDate = DateFormatter.todayISO();
  String? _selectedWorkerId;
  DateTime _currentMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        final cubit = context.read<AppCubit>();
        final activeProject = state.data.activeProject;
        final workers = state.data.workers;

        // Se não houver obra ativa
        if (activeProject == null || activeProject.id.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: AppColors.primaryBorder, style: BorderStyle.solid),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.construction,
                        size: 48, color: AppColors.primary),
                    const SizedBox(height: 16),
                    Text('Configure sua Obra',
                        style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Para registrar o ponto, você precisa ter uma obra selecionada como ativa no sistema.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSubtle),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Título & Subtítulo ─────────────────────────────────────────
              Text('Livro de Ponto', style: AppTextStyles.displayLarge),
              const SizedBox(height: 4),
              Text(
                'Controle profissional de jornada e produção.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSubtle),
              ),
              const SizedBox(height: 20),

              // ── Toggle de Modo (Por Data vs Por Equipe) ─────────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _modeTab(
                      icon: LucideIcons.calendar,
                      label: 'Por Data',
                      isSelected: _viewMode == AttendanceViewMode.date,
                      onTap: () =>
                          setState(() => _viewMode = AttendanceViewMode.date),
                    ),
                    _modeTab(
                      icon: LucideIcons.users,
                      label: 'Por Equipe',
                      isSelected: _viewMode == AttendanceViewMode.worker,
                      onTap: () =>
                          setState(() => _viewMode = AttendanceViewMode.worker),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Conteúdo por Modo ──────────────────────────────────────────
              if (_viewMode == AttendanceViewMode.date)
                _buildDateMode(context, cubit, state, activeProject, workers)
              else
                _buildWorkerMode(context, cubit, state, activeProject, workers),
            ],
          ),
        );
      },
    );
  }

  Widget _modeTab({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color:
                    isSelected ? AppColors.textHeadline : AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color:
                      isSelected ? AppColors.textHeadline : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── MODO 1: Por Data ────────────────────────────────────────────────────────
  Widget _buildDateMode(
    BuildContext context,
    AppCubit cubit,
    AppStateModel state,
    dynamic activeProject,
    List<Worker> workers,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          // Header de Data
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: const Icon(LucideIcons.calendar,
                              color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: InkWell(
                          onTap: () async {
                            final initialDate =
                                DateTime.tryParse(_selectedDate) ??
                                    DateTime.now();
                            final minDate =
                                DateTime.tryParse(activeProject.startDate) ??
                                    DateTime(2020);
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: initialDate.isAfter(DateTime.now())
                                  ? DateTime.now()
                                  : (initialDate.isBefore(minDate)
                                      ? minDate
                                      : initialDate),
                              firstDate: minDate,
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() {
                                _selectedDate =
                                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              });
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('REGISTRANDO PONTO PARA:',
                                  style: AppTextStyles.labelSmall),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                    DateFormatter.toBR(_selectedDate),
                                    style: AppTextStyles.headlineSmall.copyWith(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(LucideIcons.chevronDown,
                                      size: 16, color: AppColors.textSubtle),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ),
                      ],
                    ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        '${workers.length} Colaboradores',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSubtle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Lista de Trabalhadores com Botões
          if (workers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                'Nenhum colaborador na obra.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textMuted),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: workers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final w = workers[index];
                final attRecord = state.data.attendance.firstWhere(
                  (a) =>
                      a.workerId == w.id &&
                      a.projectId == activeProject.id &&
                      a.date == _selectedDate,
                  orElse: () => Attendance(
                    id: '',
                    workerId: '',
                    projectId: '',
                    date: '',
                    type: '',
                    valueEarned: 0,
                    createdAt: DateTime.now(),
                  ),
                );

                final currentType = attRecord.type;

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.teamAccent.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              w.name.isNotEmpty ? w.name[0].toUpperCase() : '?',
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: AppColors.teamAccent,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.name,
                                  style: AppTextStyles.bodyLarge
                                      .copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  w.role.toUpperCase(),
                                  style: AppTextStyles.labelSmall
                                      .copyWith(fontSize: 9),
                                ),
                              ],
                            ),
                          ),
                          if (currentType.isNotEmpty)
                            IconButton(
                              icon: const Icon(LucideIcons.trash2,
                                  size: 16, color: AppColors.textMuted),
                              onPressed: () {
                                cubit.removeAttendance(
                                    workerId: w.id, dateStr: _selectedDate);
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                  minWidth: 28, minHeight: 28),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Botões Inteira, Meia, Falta
                      Row(
                        children: [
                          _statusButton(
                            label: 'INTEIRA',
                            isActive: currentType == AttendanceType.full.value,
                            activeColor: AppColors.statusFull,
                            onTap: () async {
                              final err = await cubit.setAttendance(
                                worker: w,
                                type: AttendanceType.full,
                                dateStr: _selectedDate,
                              );
                              if (err != null && context.mounted) {
                                _showConflictDialog(context, err);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          _statusButton(
                            label: 'MEIA',
                            isActive: currentType == AttendanceType.half.value,
                            activeColor: AppColors.statusHalf,
                            onTap: () async {
                              final err = await cubit.setAttendance(
                                worker: w,
                                type: AttendanceType.half,
                                dateStr: _selectedDate,
                              );
                              if (err != null && context.mounted) {
                                _showConflictDialog(context, err);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          _statusButton(
                            label: 'FALTA',
                            isActive:
                                currentType == AttendanceType.absent.value,
                            activeColor: AppColors.statusAbsent,
                            onTap: () async {
                              final err = await cubit.setAttendance(
                                worker: w,
                                type: AttendanceType.absent,
                                dateStr: _selectedDate,
                              );
                              if (err != null && context.mounted) {
                                _showConflictDialog(context, err);
                              }
                            },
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
    );
  }

  Widget _statusButton({
    required String label,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? activeColor : AppColors.borderMedium,
              width: 1,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: isActive ? Colors.white : AppColors.textMuted,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  // ── MODO 2: Por Equipe (Calendário Individual) ──────────────────────────────
  Widget _buildWorkerMode(
    BuildContext context,
    AppCubit cubit,
    AppStateModel state,
    dynamic activeProject,
    List<Worker> workers,
  ) {
    if (workers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Nenhum colaborador cadastrado.',
              style: AppTextStyles.bodyMedium),
        ),
      );
    }

    _selectedWorkerId ??= workers.first.id;
    final selectedWorker = workers.firstWhere(
      (w) => w.id == _selectedWorkerId,
      orElse: () => workers.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SELECIONAR FUNCIONÁRIO', style: AppTextStyles.labelSmall),
        const SizedBox(height: 8),

        // Lista Horizontal de Seleção de Colaboradores
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: workers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final w = workers[index];
              final isSelected = w.id == selectedWorker.id;

              return GestureDetector(
                onTap: () => setState(() => _selectedWorkerId = w.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderLight,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : AppColors.borderLight,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          w.name.isNotEmpty ? w.name[0].toUpperCase() : '?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textHeadline,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        w.name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textHeadline,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Card do Calendário Mensal
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              // Mês & Navegação
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _monthName(_currentMonth.month, _currentMonth.year),
                    style: AppTextStyles.headlineSmall.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.chevronLeft, size: 20),
                        onPressed: () {
                          setState(() {
                            _currentMonth = DateTime(
                              _currentMonth.year,
                              _currentMonth.month - 1,
                              1,
                            );
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.chevronRight, size: 20),
                        onPressed: () {
                          setState(() {
                            _currentMonth = DateTime(
                              _currentMonth.year,
                              _currentMonth.month + 1,
                              1,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Cabeçalho dos Dias da Semana
              Row(
                children: ['DOM', 'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB']
                    .map((d) => Expanded(
                          child: Center(
                            child: Text(d,
                                style: AppTextStyles.labelSmall
                                    .copyWith(fontSize: 9)),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),

              // Grid de Dias do Mês
              _buildMonthGrid(cubit, state, activeProject, selectedWorker),
              const SizedBox(height: 20),
              const Divider(color: AppColors.borderLight, height: 1),
              const SizedBox(height: 16),

              // Legenda
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _legendDot(AppColors.statusFull, 'Inteira'),
                  _legendDot(AppColors.statusHalf, 'Meia'),
                  _legendDot(AppColors.statusAbsent, 'Falta'),
                  _legendDot(AppColors.borderMedium, 'Pendente'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid(
    AppCubit cubit,
    AppStateModel state,
    dynamic activeProject,
    Worker worker,
  ) {
    final year = _currentMonth.year;
    final month = _currentMonth.month;
    final firstDayOfWeek = DateTime(year, month, 1).weekday % 7; // 0 = Domingo
    final totalDays = DateTime(year, month + 1, 0).day;
    final now = DateTime.now();

    final cells = <Widget>[];

    // Espaçamentos anteriores
    for (int i = 0; i < firstDayOfWeek; i++) {
      cells.add(const SizedBox());
    }

    // Dias do mês
    for (int day = 1; day <= totalDays; day++) {
      final dateObj = DateTime(year, month, day);
      final dateStr =
          '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

      final isFuture = dateObj.isAfter(DateTime(now.year, now.month, now.day));
      final minDate =
          DateTime.tryParse(activeProject.startDate) ?? DateTime(2020);
      final isBeforeProject =
          dateObj.isBefore(DateTime(minDate.year, minDate.month, minDate.day));
      final isDisabled = isFuture || isBeforeProject;

      final attRecord = state.data.attendance.firstWhere(
        (a) =>
            a.workerId == worker.id &&
            a.projectId == activeProject.id &&
            a.date == dateStr,
        orElse: () => Attendance(
          id: '',
          workerId: '',
          projectId: '',
          date: '',
          type: '',
          valueEarned: 0,
          createdAt: DateTime.now(),
        ),
      );

      Color bgColor = Colors.white;
      Color textColor = AppColors.textHeadline;
      if (attRecord.type == AttendanceType.full.value) {
        bgColor = AppColors.statusFull;
        textColor = Colors.white;
      } else if (attRecord.type == AttendanceType.half.value) {
        bgColor = AppColors.statusHalf;
        textColor = Colors.white;
      } else if (attRecord.type == AttendanceType.absent.value) {
        bgColor = AppColors.statusAbsent;
        textColor = Colors.white;
      }

      cells.add(
        GestureDetector(
          onTap: isDisabled
              ? null
              : () async {
                  // Ciclo: Vazio -> Inteira -> Meia -> Falta -> Vazio
                  if (attRecord.type.isEmpty) {
                    final err = await cubit.setAttendance(
                      worker: worker,
                      type: AttendanceType.full,
                      dateStr: dateStr,
                    );
                    if (err != null && mounted)
                      _showConflictDialog(context, err);
                  } else if (attRecord.type == AttendanceType.full.value) {
                    await cubit.setAttendance(
                      worker: worker,
                      type: AttendanceType.half,
                      dateStr: dateStr,
                    );
                  } else if (attRecord.type == AttendanceType.half.value) {
                    await cubit.setAttendance(
                      worker: worker,
                      type: AttendanceType.absent,
                      dateStr: dateStr,
                    );
                  } else {
                    await cubit.removeAttendance(
                      workerId: worker.id,
                      dateStr: dateStr,
                    );
                  }
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isDisabled ? Colors.transparent : bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled
                    ? Colors.transparent
                    : (attRecord.type.isEmpty
                        ? AppColors.borderLight
                        : bgColor),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              day.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDisabled
                    ? AppColors.textMuted.withOpacity(0.3)
                    : textColor,
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodyMedium.copyWith(fontSize: 11)),
      ],
    );
  }

  void _showConflictDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(LucideIcons.alertTriangle, color: AppColors.statusHalf),
            const SizedBox(width: 8),
            Text('Conflito de Presença', style: AppTextStyles.headlineSmall),
          ],
        ),
        content: Text(message, style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  String _monthName(int month, int year) {
    final names = [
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
    return '${names[month - 1]} De $year';
  }
}
