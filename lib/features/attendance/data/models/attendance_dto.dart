import '../../domain/models/attendance.dart';

/// DTO (Data Transfer Object) para o registro de presença vindo do Supabase.
class AttendanceDto {
  final String id;
  final String workerId;
  final String projectId;
  final String date;
  final String type;
  final double valueEarned;
  final String? observation;
  final String createdAt;

  const AttendanceDto({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.date,
    required this.type,
    required this.valueEarned,
    this.observation,
    required this.createdAt,
  });

  /// Cria um [AttendanceDto] a partir do modelo de domínio [Attendance].
  factory AttendanceDto.fromDomain(Attendance attendance) {
    return AttendanceDto(
      id: attendance.id,
      workerId: attendance.workerId,
      projectId: attendance.projectId,
      date: attendance.date,
      type: attendance.type,
      valueEarned: attendance.valueEarned,
      observation: attendance.observation,
      createdAt: attendance.createdAt.toIso8601String(),
    );
  }

  /// Desserializa um mapa JSON retornado pelo Supabase em um [AttendanceDto].
  factory AttendanceDto.fromJson(Map<String, dynamic> json) {
    return AttendanceDto(
      id: json['id'] as String,
      workerId: json['worker_id'] as String,
      projectId: json['project_id'] as String,
      date: json['date'] as String,
      type: json['type'] as String,
      valueEarned: (json['value_earned'] as num).toDouble(),
      observation: json['observation'] as String?,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'worker_id': workerId,
      'project_id': projectId,
      'date': date,
      'type': type,
      'value_earned': valueEarned,
      'observation': observation,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [Attendance].
  Attendance toDomain() {
    return Attendance(
      id: id,
      workerId: workerId,
      projectId: projectId,
      date: date,
      type: type,
      valueEarned: valueEarned,
      observation: observation,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
