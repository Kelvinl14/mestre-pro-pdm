import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../features/attendance/domain/models/attendance.dart';
import '../../features/auth/domain/models/user_profile.dart';
import '../../features/projects/domain/models/project.dart';
import '../../features/settings/domain/models/custom_field_definition.dart';
import '../../features/settings/domain/models/custom_field_value.dart';
import '../../features/workers/domain/models/worker.dart';
import '../../shared/enums/attendance_type.dart';
import '../services/mestre_pro_repository.dart';
import '../ui/components/app_drawer.dart';

class AppStateModel extends Equatable {
  final UserProfile? user;
  final MestreProPage activePage;
  final MestreProState data;
  final bool isLoading;
  final String? errorMessage;
  final bool authChecked;

  const AppStateModel({
    this.user,
    this.activePage = MestreProPage.dashboard,
    this.data = const MestreProState(),
    this.isLoading = false,
    this.errorMessage,
    this.authChecked = false,
  });

  bool get isAuthenticated => user != null;

  AppStateModel copyWith({
    UserProfile? user,
    bool clearUser = false,
    MestreProPage? activePage,
    MestreProState? data,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? authChecked,
  }) {
    return AppStateModel(
      user: clearUser ? null : (user ?? this.user),
      activePage: activePage ?? this.activePage,
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      authChecked: authChecked ?? this.authChecked,
    );
  }

  @override
  List<Object?> get props => [
        user,
        activePage,
        data,
        isLoading,
        errorMessage,
        authChecked,
      ];
}

class AppCubit extends Cubit<AppStateModel> {
  AppCubit({MestreProRepository? repository})
      : _repository = repository ?? MestreProRepository(),
        super(const AppStateModel());

  final MestreProRepository _repository;
  final _uuid = const Uuid();

  // ── Inicialização de Sessão ────────────────────────────────────────────────
  Future<void> checkAuth() async {
    emit(state.copyWith(isLoading: true));
    try {
      final profile = await _repository.getCurrentProfile();
      if (profile != null) {
        // Carrega cache local imediatamente
        final localData = await _repository.loadLocalState(profile.id);
        emit(state.copyWith(
          user: profile,
          data: localData,
          authChecked: true,
          isLoading: false,
          activePage: profile.role == 'WORKER'
              ? MestreProPage.attendance
              : MestreProPage.dashboard,
        ));

        // Busca dados remotos em background
        _loadRemoteData(profile.id);
      } else {
        emit(state.copyWith(
          clearUser: true,
          authChecked: true,
          isLoading: false,
          data: const MestreProState(),
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        authChecked: true,
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _loadRemoteData(String userId) async {
    try {
      final remoteData = await _repository.loadRemoteState(userId);
      emit(state.copyWith(data: remoteData));
    } catch (_) {}
  }

  // ── Navegação de Páginas ───────────────────────────────────────────────────
  void setPage(MestreProPage page) {
    emit(state.copyWith(activePage: page));
  }

  // ── Autenticação ───────────────────────────────────────────────────────────
  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _repository.signIn(email, password);
      await checkAuth();
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> registerMaster(String name, String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _repository.signUpMaster(name, email, password);
      await checkAuth();
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> registerWorkerWithCode(
      String name, String email, String password, String code) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _repository.signUpWorkerWithCode(
        name: name,
        email: email,
        password: password,
        code: code,
      );
      await checkAuth();
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> logout() async {
    await _repository.signOut();
    emit(const AppStateModel(authChecked: true));
  }

  // ── Projetos ───────────────────────────────────────────────────────────────
  void setActiveProject(String projectId) {
    final updatedData = state.data.copyWith(activeProjectId: projectId);
    emit(state.copyWith(data: updatedData));
    if (state.user != null) {
      _repository.saveLocalState(state.user!.id, updatedData);
    }
  }

  Future<void> addProject({
    required String name,
    required String location,
    required String responsible,
    required String startDate,
    String? endDate,
    Map<String, String> customValues = const {},
  }) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final projectId = _uuid.v4();
    final now = DateTime.now();

    final newProject = Project(
      id: projectId,
      masterId: userId,
      name: name,
      location: location,
      responsible: responsible,
      startDate: startDate,
      endDate: endDate,
      status: 'active',
      createdAt: now,
    );

    final newFieldValues = customValues.entries.map((e) {
      return CustomFieldValue(
        id: _uuid.v4(),
        fieldId: e.key,
        entityId: projectId,
        value: e.value,
        createdAt: now,
      );
    }).toList();

    // UI Otimista
    final previousData = state.data;
    final optimisticData = state.data.copyWith(
      projects: [...state.data.projects, newProject],
      activeProjectId: state.data.activeProjectId ?? projectId,
      fieldValues: [...state.data.fieldValues, ...newFieldValues],
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.saveProjectRemote(userId, newProject);
      await _repository.saveCustomValuesRemote(newFieldValues);
    } catch (e) {
      // Rollback
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao salvar projeto na nuvem.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  Future<void> editProject({
    required Project project,
    Map<String, String> customValues = const {},
  }) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final now = DateTime.now();

    final updatedFieldValues = customValues.entries.map((e) {
      final existing = state.data.fieldValues.firstWhere(
        (v) => v.entityId == project.id && v.fieldId == e.key,
        orElse: () => CustomFieldValue(
          id: _uuid.v4(),
          fieldId: e.key,
          entityId: project.id,
          value: e.value,
          createdAt: now,
        ),
      );
      return existing.copyWith(value: e.value);
    }).toList();

    // UI Otimista
    final previousData = state.data;
    final otherFieldValues = state.data.fieldValues
        .where((v) => v.entityId != project.id)
        .toList();

    final optimisticData = state.data.copyWith(
      projects: state.data.projects
          .map((p) => p.id == project.id ? project : p)
          .toList(),
      fieldValues: [...otherFieldValues, ...updatedFieldValues],
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.saveProjectRemote(userId, project);
      await _repository.saveCustomValuesRemote(updatedFieldValues);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao atualizar projeto na nuvem.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  Future<void> deleteProject(String projectId) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final previousData = state.data;

    final remainingProjects =
        state.data.projects.where((p) => p.id != projectId).toList();
    final newActiveId = state.data.activeProjectId == projectId
        ? (remainingProjects.isNotEmpty ? remainingProjects.first.id : null)
        : state.data.activeProjectId;

    final optimisticData = state.data.copyWith(
      projects: remainingProjects,
      activeProjectId: newActiveId,
      clearActiveProject: newActiveId == null,
      fieldValues: state.data.fieldValues
          .where((v) => v.entityId != projectId)
          .toList(),
      attendance: state.data.attendance
          .where((a) => a.projectId != projectId)
          .toList(),
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.deleteProjectRemote(userId, projectId);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao excluir projeto.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  // ── Trabalhadores ──────────────────────────────────────────────────────────
  Future<void> addWorker({
    required String name,
    required String role,
    required String paymentType,
    required double baseValue,
    Map<String, String> customValues = const {},
  }) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final workerId = _uuid.v4();
    final now = DateTime.now();

    final newWorker = Worker(
      id: workerId,
      masterId: userId,
      name: name,
      role: role.isNotEmpty ? role : 'Operacional',
      paymentType: paymentType,
      baseValue: baseValue,
      isActive: true,
      createdAt: now,
    );

    final newFieldValues = customValues.entries.map((e) {
      return CustomFieldValue(
        id: _uuid.v4(),
        fieldId: e.key,
        entityId: workerId,
        value: e.value,
        createdAt: now,
      );
    }).toList();

    final previousData = state.data;
    final optimisticData = state.data.copyWith(
      workers: [...state.data.workers, newWorker],
      fieldValues: [...state.data.fieldValues, ...newFieldValues],
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.saveWorkerRemote(userId, newWorker);
      await _repository.saveCustomValuesRemote(newFieldValues);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao cadastrar trabalhador.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  Future<void> editWorker({
    required Worker worker,
    Map<String, String> customValues = const {},
  }) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final now = DateTime.now();

    final updatedFieldValues = customValues.entries.map((e) {
      final existing = state.data.fieldValues.firstWhere(
        (v) => v.entityId == worker.id && v.fieldId == e.key,
        orElse: () => CustomFieldValue(
          id: _uuid.v4(),
          fieldId: e.key,
          entityId: worker.id,
          value: e.value,
          createdAt: now,
        ),
      );
      return existing.copyWith(value: e.value);
    }).toList();

    final previousData = state.data;
    final otherFieldValues =
        state.data.fieldValues.where((v) => v.entityId != worker.id).toList();

    final optimisticData = state.data.copyWith(
      workers: state.data.workers
          .map((w) => w.id == worker.id ? worker : w)
          .toList(),
      fieldValues: [...otherFieldValues, ...updatedFieldValues],
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.saveWorkerRemote(userId, worker);
      await _repository.saveCustomValuesRemote(updatedFieldValues);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao atualizar trabalhador.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  Future<void> deleteWorker(String workerId) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final previousData = state.data;

    final optimisticData = state.data.copyWith(
      workers: state.data.workers.where((w) => w.id != workerId).toList(),
      fieldValues: state.data.fieldValues
          .where((v) => v.entityId != workerId)
          .toList(),
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.deleteWorkerRemote(userId, workerId);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao excluir trabalhador.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  // ── Presença / Livro de Ponto (com validação RN-001 e cálculo RN-002) ────────
  Future<String?> setAttendance({
    required Worker worker,
    required AttendanceType type,
    required String dateStr,
  }) async {
    final activeProject = state.data.activeProject;
    if (activeProject == null) return 'Nenhuma obra ativa selecionada.';

    // RN-001: Validação de Conflito de Presença entre Obras distintas
    final conflict = state.data.attendance.any((a) =>
        a.workerId == worker.id &&
        a.date == dateStr &&
        a.projectId != activeProject.id &&
        (a.type == AttendanceType.full.value ||
            a.type == AttendanceType.half.value));

    if (conflict) {
      return 'Este funcionário já possui presença registrada em outra obra neste dia.';
    }

    // RN-002: Cálculo do valor ganho proporcional
    final valueEarned = Attendance.calculateValue(type.value, worker.baseValue);

    final existingIndex = state.data.attendance.indexWhere((a) =>
        a.workerId == worker.id &&
        a.projectId == activeProject.id &&
        a.date == dateStr);

    final recordId =
        existingIndex >= 0 ? state.data.attendance[existingIndex].id : _uuid.v4();
    final now = DateTime.now();

    final newRecord = Attendance(
      id: recordId,
      workerId: worker.id,
      projectId: activeProject.id,
      date: dateStr,
      type: type.value,
      valueEarned: valueEarned,
      createdAt: existingIndex >= 0
          ? state.data.attendance[existingIndex].createdAt
          : now,
    );

    final previousData = state.data;
    List<Attendance> updatedAttendance = List.from(state.data.attendance);
    if (existingIndex >= 0) {
      updatedAttendance[existingIndex] = newRecord;
    } else {
      updatedAttendance.add(newRecord);
    }

    final optimisticData = state.data.copyWith(attendance: updatedAttendance);
    emit(state.copyWith(data: optimisticData));

    if (state.user != null) {
      await _repository.saveLocalState(state.user!.id, optimisticData);
    }

    try {
      await _repository.saveAttendanceRemote(newRecord);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao salvar presença.'));
      if (state.user != null) {
        await _repository.saveLocalState(state.user!.id, previousData);
      }
    }
    return null;
  }

  Future<void> removeAttendance({
    required String workerId,
    required String dateStr,
  }) async {
    final activeProject = state.data.activeProject;
    if (activeProject == null) return;

    final previousData = state.data;
    final updatedAttendance = state.data.attendance
        .where((a) => !(a.workerId == workerId &&
            a.projectId == activeProject.id &&
            a.date == dateStr))
        .toList();

    final optimisticData = state.data.copyWith(attendance: updatedAttendance);
    emit(state.copyWith(data: optimisticData));

    if (state.user != null) {
      await _repository.saveLocalState(state.user!.id, optimisticData);
    }

    try {
      await _repository.deleteAttendanceRemote(workerId, activeProject.id, dateStr);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao remover presença.'));
      if (state.user != null) {
        await _repository.saveLocalState(state.user!.id, previousData);
      }
    }
  }

  // ── Campos Personalizados (Configurações) ──────────────────────────────────
  Future<void> addCustomField({
    required String label,
    required String entity, // 'WORKER' | 'PROJECT'
    required String type, // 'text' | 'number' | 'date' | 'select'
    required bool required,
  }) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final newId = _uuid.v4();
    final currentEntityFields =
        state.data.fieldDefinitions.where((d) => d.entity == entity).toList();

    final newDef = CustomFieldDefinition(
      id: newId,
      masterId: userId,
      entity: entity,
      label: label,
      type: type,
      required: required,
      order: currentEntityFields.length,
      createdAt: DateTime.now(),
    );

    final previousData = state.data;
    final optimisticData = state.data.copyWith(
      fieldDefinitions: [...state.data.fieldDefinitions, newDef],
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.saveCustomFieldRemote(userId, newDef);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao adicionar campo personalizado.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }

  Future<void> removeCustomField(String fieldId) async {
    if (state.user == null) return;
    final userId = state.user!.id;
    final previousData = state.data;

    final optimisticData = state.data.copyWith(
      fieldDefinitions:
          state.data.fieldDefinitions.where((d) => d.id != fieldId).toList(),
      fieldValues:
          state.data.fieldValues.where((v) => v.fieldId != fieldId).toList(),
    );

    emit(state.copyWith(data: optimisticData));
    await _repository.saveLocalState(userId, optimisticData);

    try {
      await _repository.deleteCustomFieldRemote(userId, fieldId);
    } catch (e) {
      emit(state.copyWith(data: previousData, errorMessage: 'Erro ao excluir campo personalizado.'));
      await _repository.saveLocalState(userId, previousData);
    }
  }
}
