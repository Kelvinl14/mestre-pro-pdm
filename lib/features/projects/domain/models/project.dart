import 'package:equatable/equatable.dart';

/// Modelo de domínio para um projeto de obra/serviço.
class Project extends Equatable {
  /// Identificador único do projeto.
  final String id;

  /// ID do MASTER proprietário do projeto.
  final String masterId;

  /// Nome do projeto.
  final String name;

  /// Localização/endereço do projeto.
  final String location;

  /// Nome do responsável pelo projeto.
  final String responsible;

  /// Data de início no formato ISO 'YYYY-MM-DD'.
  final String startDate;

  /// Data de término no formato ISO 'YYYY-MM-DD' (opcional).
  final String? endDate;

  /// Status do projeto: 'active' ou 'completed'.
  final String status;

  /// Data e hora de criação do registro.
  final DateTime createdAt;

  const Project({
    required this.id,
    required this.masterId,
    required this.name,
    required this.location,
    required this.responsible,
    required this.startDate,
    this.endDate,
    this.status = 'active',
    required this.createdAt,
  });

  /// Retorna true se o projeto estiver ativo.
  bool get isActive => status == 'active';

  /// Retorna uma cópia do projeto com os campos informados substituídos.
  Project copyWith({
    String? id,
    String? masterId,
    String? name,
    String? location,
    String? responsible,
    String? startDate,
    String? endDate,
    String? status,
    DateTime? createdAt,
  }) {
    return Project(
      id: id ?? this.id,
      masterId: masterId ?? this.masterId,
      name: name ?? this.name,
      location: location ?? this.location,
      responsible: responsible ?? this.responsible,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        masterId,
        name,
        location,
        responsible,
        startDate,
        endDate,
        status,
        createdAt,
      ];
}
