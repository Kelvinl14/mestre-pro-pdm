import '../../domain/models/worker.dart';

/// DTO (Data Transfer Object) para o trabalhador vindo do Supabase.
class WorkerDto {
  final String id;
  final String masterId;
  final String name;
  final String role;
  final String paymentType;
  final double baseValue;
  final bool isActive;
  final String createdAt;

  const WorkerDto({
    required this.id,
    required this.masterId,
    required this.name,
    required this.role,
    required this.paymentType,
    required this.baseValue,
    required this.isActive,
    required this.createdAt,
  });

  /// Cria um [WorkerDto] a partir do modelo de domínio [Worker].
  factory WorkerDto.fromDomain(Worker worker) {
    return WorkerDto(
      id: worker.id,
      masterId: worker.masterId,
      name: worker.name,
      role: worker.role,
      paymentType: worker.paymentType,
      baseValue: worker.baseValue,
      isActive: worker.isActive,
      createdAt: worker.createdAt.toIso8601String(),
    );
  }

  /// Desserializa um mapa JSON retornado pelo Supabase em um [WorkerDto].
  factory WorkerDto.fromJson(Map<String, dynamic> json) {
    return WorkerDto(
      id: json['id'] as String,
      masterId: json['master_id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      paymentType: json['payment_type'] as String,
      baseValue: (json['base_value'] as num).toDouble(),
      isActive: json['is_active'] as bool,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'master_id': masterId,
      'name': name,
      'role': role,
      'payment_type': paymentType,
      'base_value': baseValue,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [Worker].
  Worker toDomain() {
    return Worker(
      id: id,
      masterId: masterId,
      name: name,
      role: role,
      paymentType: paymentType,
      baseValue: baseValue,
      isActive: isActive,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
