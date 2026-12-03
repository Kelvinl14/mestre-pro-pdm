import 'package:equatable/equatable.dart';

/// Modelo de domínio para um registro de presença/frequência.
class Attendance extends Equatable {
  /// Identificador único do registro.
  final String id;

  /// ID do trabalhador referenciado.
  final String workerId;

  /// ID do projeto referenciado.
  final String projectId;

  /// Data do registro no formato ISO 'YYYY-MM-DD'.
  final String date;

  /// Tipo de presença: 'INTEIRA', 'MEIA' ou 'FALTA'.
  final String type;

  /// Valor monetário ganho pelo trabalhador neste dia.
  final double valueEarned;

  /// Observação opcional sobre o registro.
  final String? observation;

  /// Data e hora de criação do registro.
  final DateTime createdAt;

  const Attendance({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.date,
    required this.type,
    required this.valueEarned,
    this.observation,
    required this.createdAt,
  });

  /// Calcula o valor ganho com base no tipo de presença e no valor base do trabalhador.
  static double calculateValue(String type, double baseValue) {
    switch (type) {
      case 'INTEIRA':
        return baseValue;
      case 'MEIA':
        return baseValue * 0.5;
      default:
        return 0.0;
    }
  }

  /// Retorna uma cópia do registro com os campos informados substituídos.
  Attendance copyWith({
    String? id,
    String? workerId,
    String? projectId,
    String? date,
    String? type,
    double? valueEarned,
    String? observation,
    DateTime? createdAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      projectId: projectId ?? this.projectId,
      date: date ?? this.date,
      type: type ?? this.type,
      valueEarned: valueEarned ?? this.valueEarned,
      observation: observation ?? this.observation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        workerId,
        projectId,
        date,
        type,
        valueEarned,
        observation,
        createdAt,
      ];
}
