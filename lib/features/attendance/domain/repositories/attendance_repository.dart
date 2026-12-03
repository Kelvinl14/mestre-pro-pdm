import '../models/attendance.dart';

/// Contrato do repositório de presenças.
abstract class AttendanceRepository {
  /// Retorna todos os registros de presença de um determinado projeto.
  Future<List<Attendance>> getAttendanceByProject({required String projectId});

  /// Retorna todos os registros de presença de um determinado trabalhador.
  Future<List<Attendance>> getAttendanceByWorker({required String workerId});

  /// Insere ou atualiza um registro de presença (upsert por workerId+projectId+date).
  Future<Attendance> upsertAttendance(Attendance attendance);

  /// Remove um registro de presença pela combinação de trabalhador, projeto e data.
  Future<void> deleteAttendance({
    required String workerId,
    required String projectId,
    required String date,
  });

  /// Verifica se o trabalhador já possui presença 'INTEIRA' ou 'MEIA' em outro projeto
  /// na mesma data. Retorna true se houver conflito.
  Future<bool> hasConflict({
    required String workerId,
    required String date,
    required String excludeProjectId,
  });
}
