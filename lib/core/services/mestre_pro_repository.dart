import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/storage_keys.dart';
import '../../features/attendance/data/models/attendance_dto.dart';
import '../../features/attendance/domain/models/attendance.dart';
import '../../features/auth/domain/models/user_profile.dart';
import '../../features/projects/data/models/project_dto.dart';
import '../../features/projects/domain/models/project.dart';
import '../../features/settings/data/models/custom_field_definition_dto.dart';
import '../../features/settings/data/models/custom_field_value_dto.dart';
import '../../features/settings/domain/models/custom_field_definition.dart';
import '../../features/settings/domain/models/custom_field_value.dart';
import '../../features/workers/data/models/worker_dto.dart';
import '../../features/workers/domain/models/worker.dart';

class MestreProState {
  final List<Project> projects;
  final List<Worker> workers;
  final List<Attendance> attendance;
  final String? activeProjectId;
  final List<CustomFieldDefinition> fieldDefinitions;
  final List<CustomFieldValue> fieldValues;

  const MestreProState({
    this.projects = const [],
    this.workers = const [],
    this.attendance = const [],
    this.activeProjectId,
    this.fieldDefinitions = const [],
    this.fieldValues = const [],
  });

  Project? get activeProject {
    if (activeProjectId == null) return projects.isNotEmpty ? projects.first : null;
    return projects.firstWhere(
      (p) => p.id == activeProjectId,
      orElse: () => projects.isNotEmpty
          ? projects.first
          : Project(
              id: '',
              masterId: '',
              name: 'Nenhuma Obra Ativa',
              location: '',
              responsible: '',
              startDate: '',
              createdAt: DateTime.now(),
            ),
    );
  }

  MestreProState copyWith({
    List<Project>? projects,
    List<Worker>? workers,
    List<Attendance>? attendance,
    String? activeProjectId,
    bool clearActiveProject = false,
    List<CustomFieldDefinition>? fieldDefinitions,
    List<CustomFieldValue>? fieldValues,
  }) {
    return MestreProState(
      projects: projects ?? this.projects,
      workers: workers ?? this.workers,
      attendance: attendance ?? this.attendance,
      activeProjectId:
          clearActiveProject ? null : (activeProjectId ?? this.activeProjectId),
      fieldDefinitions: fieldDefinitions ?? this.fieldDefinitions,
      fieldValues: fieldValues ?? this.fieldValues,
    );
  }

  Map<String, dynamic> toJson() => {
        'projects': projects
            .map((p) => ProjectDto.fromDomain(p).toJson())
            .toList(),
        'workers':
            workers.map((w) => WorkerDto.fromDomain(w).toJson()).toList(),
        'attendance': attendance
            .map((a) => AttendanceDto.fromDomain(a).toJson())
            .toList(),
        'activeProjectId': activeProjectId,
        'fieldDefinitions': fieldDefinitions
            .map((d) => CustomFieldDefinitionDto.fromDomain(d).toJson())
            .toList(),
        'fieldValues': fieldValues
            .map((v) => CustomFieldValueDto.fromDomain(v).toJson())
            .toList(),
      };

  factory MestreProState.fromJson(Map<String, dynamic> json) {
    final rawProjects = (json['projects'] as List<dynamic>?) ?? [];
    final rawWorkers = (json['workers'] as List<dynamic>?) ?? [];
    final rawAtt = (json['attendance'] as List<dynamic>?) ?? [];
    final rawDefs = (json['fieldDefinitions'] as List<dynamic>?) ?? [];
    final rawVals = (json['fieldValues'] as List<dynamic>?) ?? [];

    return MestreProState(
      projects: rawProjects
          .map((p) => ProjectDto.fromJson(p as Map<String, dynamic>).toDomain())
          .toList(),
      workers: rawWorkers
          .map((w) => WorkerDto.fromJson(w as Map<String, dynamic>).toDomain())
          .toList(),
      attendance: rawAtt
          .map((a) =>
              AttendanceDto.fromJson(a as Map<String, dynamic>).toDomain())
          .toList(),
      activeProjectId: json['activeProjectId'] as String?,
      fieldDefinitions: rawDefs
          .map((d) => CustomFieldDefinitionDto.fromJson(d as Map<String, dynamic>)
              .toDomain())
          .toList(),
      fieldValues: rawVals
          .map((v) => CustomFieldValueDto.fromJson(v as Map<String, dynamic>)
              .toDomain())
          .toList(),
    );
  }
}

class MestreProRepository {
  MestreProRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String _localKey(String userId) => 'mestrepro_db_v1_$userId';

  // ── Cache Local ────────────────────────────────────────────────────────────
  Future<MestreProState> loadLocalState(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString(_localKey(userId));
      if (dataStr != null && dataStr.isNotEmpty) {
        final json = jsonDecode(dataStr) as Map<String, dynamic>;
        return MestreProState.fromJson(json);
      }
    } catch (e) {
      debugPrint('Erro ao carregar cache local: $e');
    }
    return const MestreProState();
  }

  Future<void> saveLocalState(String userId, MestreProState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(state.toJson());
      await prefs.setString(_localKey(userId), jsonStr);
    } catch (e) {
      debugPrint('Erro ao salvar cache local: $e');
    }
  }

  // ── Carregar da Nuvem (Supabase Snapshot) ──────────────────────────────────
  Future<MestreProState> loadRemoteState(String userId) async {
    try {
      // 1. Projetos
      final projectsRes = await _client
          .from('projects')
          .select()
          .eq('master_id', userId);
      final projects = (projectsRes as List<dynamic>)
          .map((p) => ProjectDto.fromJson(p as Map<String, dynamic>).toDomain())
          .toList();

      final projectIds = projects.map((p) => p.id).toList();

      // 2. Trabalhadores
      final workersRes = await _client
          .from('workers')
          .select()
          .eq('master_id', userId);
      final workers = (workersRes as List<dynamic>)
          .map((w) => WorkerDto.fromJson(w as Map<String, dynamic>).toDomain())
          .toList();

      // 3. Presenças
      List<Attendance> attendance = [];
      if (projectIds.isNotEmpty) {
        final attRes = await _client
            .from('attendance')
            .select()
            .filter('project_id', 'in', projectIds);
        attendance = (attRes as List<dynamic>)
            .map((a) =>
                AttendanceDto.fromJson(a as Map<String, dynamic>).toDomain())
            .toList();
      }

      // 4. Definições de Campos
      final defsRes = await _client
          .from('custom_field_definitions')
          .select()
          .eq('master_id', userId);
      final definitions = (defsRes as List<dynamic>)
          .map((d) => CustomFieldDefinitionDto.fromJson(d as Map<String, dynamic>)
              .toDomain())
          .toList();

      final defIds = definitions.map((d) => d.id).toList();

      // 5. Valores de Campos
      List<CustomFieldValue> fieldValues = [];
      if (defIds.isNotEmpty) {
        final valRes = await _client
            .from('custom_field_values')
            .select()
            .filter('field_id', 'in', defIds);
        fieldValues = (valRes as List<dynamic>)
            .map((v) => CustomFieldValueDto.fromJson(v as Map<String, dynamic>)
                .toDomain())
            .toList();
      }

      final localState = await loadLocalState(userId);
      final activeProjectId = localState.activeProjectId ??
          (projects.isNotEmpty ? projects.first.id : null);

      final newState = MestreProState(
        projects: projects,
        workers: workers,
        attendance: attendance,
        activeProjectId: activeProjectId,
        fieldDefinitions: definitions,
        fieldValues: fieldValues,
      );

      await saveLocalState(userId, newState);
      return newState;
    } catch (e) {
      debugPrint('Falha ao obter snapshot do Supabase: $e');
      return loadLocalState(userId);
    }
  }

  // ── Operações de Projetos ──────────────────────────────────────────────────
  Future<void> saveProjectRemote(String userId, Project project) async {
    try {
      await _client.from('projects').upsert(
            ProjectDto.fromDomain(project).toJson(),
            onConflict: 'id',
          );
    } catch (e) {
      debugPrint('Erro ao sincronizar projeto com Supabase: $e');
      rethrow;
    }
  }

  Future<void> deleteProjectRemote(String userId, String projectId) async {
    try {
      await _client
          .from('projects')
          .delete()
          .eq('id', projectId)
          .eq('master_id', userId);
    } catch (e) {
      debugPrint('Erro ao excluir projeto no Supabase: $e');
      rethrow;
    }
  }

  // ── Operações de Trabalhadores ─────────────────────────────────────────────
  Future<void> saveWorkerRemote(String userId, Worker worker) async {
    try {
      await _client.from('workers').upsert(
            WorkerDto.fromDomain(worker).toJson(),
            onConflict: 'id',
          );
    } catch (e) {
      debugPrint('Erro ao salvar trabalhador no Supabase: $e');
      rethrow;
    }
  }

  Future<void> deleteWorkerRemote(String userId, String workerId) async {
    try {
      await _client
          .from('workers')
          .delete()
          .eq('id', workerId)
          .eq('master_id', userId);
    } catch (e) {
      debugPrint('Erro ao excluir trabalhador no Supabase: $e');
      rethrow;
    }
  }

  // ── Operações de Presença (Livro de Ponto) ──────────────────────────────────
  Future<void> saveAttendanceRemote(Attendance attendance) async {
    try {
      await _client.from('attendance').upsert(
            AttendanceDto.fromDomain(attendance).toJson(),
            onConflict: 'id',
          );
    } catch (e) {
      debugPrint('Erro ao salvar presença no Supabase: $e');
      rethrow;
    }
  }

  Future<void> deleteAttendanceRemote(
      String workerId, String projectId, String date) async {
    try {
      await _client
          .from('attendance')
          .delete()
          .match({
            'worker_id': workerId,
            'project_id': projectId,
            'date': date,
          });
    } catch (e) {
      debugPrint('Erro ao excluir presença no Supabase: $e');
      rethrow;
    }
  }

  // ── Operações de Campos Customizados ───────────────────────────────────────
  Future<void> saveCustomFieldRemote(
      String userId, CustomFieldDefinition def) async {
    try {
      await _client.from('custom_field_definitions').upsert(
            CustomFieldDefinitionDto.fromDomain(def).toJson(),
            onConflict: 'id',
          );
    } catch (e) {
      debugPrint('Erro ao salvar campo personalizado no Supabase: $e');
      rethrow;
    }
  }

  Future<void> deleteCustomFieldRemote(String userId, String fieldId) async {
    try {
      await _client
          .from('custom_field_definitions')
          .delete()
          .eq('id', fieldId)
          .eq('master_id', userId);
    } catch (e) {
      debugPrint('Erro ao excluir campo personalizado no Supabase: $e');
      rethrow;
    }
  }

  Future<void> saveCustomValuesRemote(List<CustomFieldValue> values) async {
    if (values.isEmpty) return;
    try {
      final payload = values
          .map((v) => CustomFieldValueDto.fromDomain(v).toJson())
          .toList();
      await _client.from('custom_field_values').upsert(payload, onConflict: 'id');
    } catch (e) {
      debugPrint('Erro ao salvar valores customizados: $e');
    }
  }

  // ── Autenticação ───────────────────────────────────────────────────────────
  Future<UserProfile?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final metaName = user.userMetadata?['name'] as String? ?? user.email ?? 'Usuário';
    final metaRole = user.userMetadata?['role'] as String?;

    try {
      final profileRes = await _client
          .from('profiles')
          .select('name, role')
          .eq('id', user.id)
          .maybeSingle();

      if (profileRes != null) {
        final role = profileRes['role'] as String? ?? metaRole ?? 'MASTER';
        final name = profileRes['name'] as String? ?? metaName;
        return UserProfile(
          id: user.id,
          name: name,
          role: role,
          createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
        );
      }
    } catch (e) {
      debugPrint('Erro ao buscar perfil remoto: $e');
    }

    return UserProfile(
      id: user.id,
      name: metaName,
      role: metaRole ?? 'MASTER',
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUpMaster(String name, String email, String password) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'role': 'MASTER', 'name': name},
    );

    final userId = res.user?.id;
    if (userId != null) {
      await _client.from('profiles').upsert(
        {
          'id': userId,
          'name': name,
          'role': 'MASTER',
        },
        onConflict: 'id',
      );
    }
  }

  Future<void> signUpWorkerWithCode({
    required String name,
    required String email,
    required String password,
    required String code,
  }) async {
    // 1. Validar código de acesso
    final acRes = await _client
        .from('access_codes')
        .select('id, master_id, used, expires_at')
        .eq('code', code)
        .maybeSingle();

    if (acRes == null) throw Exception('Código inválido');
    if (acRes['used'] == true) throw Exception('Código já utilizado');

    final expiresAtStr = acRes['expires_at'] as String?;
    if (expiresAtStr != null) {
      final expiresAt = DateTime.tryParse(expiresAtStr);
      if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
        throw Exception('Código expirado');
      }
    }

    final masterId = acRes['master_id'] as String;
    final accessCodeId = acRes['id'] as String;

    // 2. Cadastrar usuário no Auth
    final signUpRes = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'role': 'WORKER', 'name': name},
    );

    final userId = signUpRes.user?.id;
    if (userId == null) throw Exception('Falha ao criar usuário');

    // 3. Upsert no Profile
    await _client.from('profiles').upsert(
      {'id': userId, 'name': name, 'role': 'WORKER'},
      onConflict: 'id',
    );

    // 4. Upsert no Workers
    await _client.from('workers').upsert(
      {
        'profile_id': userId,
        'master_id': masterId,
        'first_access': false,
      },
      onConflict: 'profile_id',
    );

    // 5. Queimar código de acesso
    await _client.from('access_codes').update({
      'used': true,
      'used_at': DateTime.now().toIso8601String(),
    }).eq('id', accessCodeId);
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(StorageKeys.userRole);
    await prefs.remove(StorageKeys.userId);
    await prefs.remove(StorageKeys.userName);
  }
}
