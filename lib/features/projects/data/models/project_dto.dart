import '../../domain/models/project.dart';

/// DTO (Data Transfer Object) para o projeto vindo do Supabase.
class ProjectDto {
  final String id;
  final String masterId;
  final String name;
  final String location;
  final String responsible;
  final String startDate;
  final String? endDate;
  final String status;
  final String createdAt;

  const ProjectDto({
    required this.id,
    required this.masterId,
    required this.name,
    required this.location,
    required this.responsible,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.createdAt,
  });

  /// Cria um [ProjectDto] a partir do modelo de domínio [Project].
  factory ProjectDto.fromDomain(Project project) {
    return ProjectDto(
      id: project.id,
      masterId: project.masterId,
      name: project.name,
      location: project.location,
      responsible: project.responsible,
      startDate: project.startDate,
      endDate: project.endDate,
      status: project.status,
      createdAt: project.createdAt.toIso8601String(),
    );
  }

  /// Desserializa um mapa JSON retornado pelo Supabase em um [ProjectDto].
  factory ProjectDto.fromJson(Map<String, dynamic> json) {
    return ProjectDto(
      id: json['id'] as String,
      masterId: json['master_id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      responsible: json['responsible'] as String,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String?,
      status: json['status'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'master_id': masterId,
      'name': name,
      'location': location,
      'responsible': responsible,
      'start_date': startDate,
      'end_date': endDate,
      'status': status,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [Project].
  Project toDomain() {
    return Project(
      id: id,
      masterId: masterId,
      name: name,
      location: location,
      responsible: responsible,
      startDate: startDate,
      endDate: endDate,
      status: status,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
