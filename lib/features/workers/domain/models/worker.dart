import 'package:equatable/equatable.dart';

/// Modelo de domínio para um trabalhador/funcionário.
class Worker extends Equatable {
  /// Identificador único do trabalhador.
  final String id;

  /// ID do MASTER ao qual este trabalhador está vinculado.
  final String masterId;

  /// Nome completo do trabalhador.
  final String name;

  /// Função ou cargo (texto livre, ex: 'Pedreiro', 'Eletricista').
  final String role;

  /// Tipo de pagamento (ex: 'Diária', 'Semanal', 'Mensal').
  final String paymentType;

  /// Valor base de pagamento utilizado nos cálculos de presença.
  final double baseValue;

  /// Indica se o trabalhador está ativo no sistema.
  final bool isActive;

  /// Data e hora de criação do registro.
  final DateTime createdAt;

  const Worker({
    required this.id,
    required this.masterId,
    required this.name,
    required this.role,
    required this.paymentType,
    required this.baseValue,
    this.isActive = true,
    required this.createdAt,
  });

  /// Retorna uma cópia do trabalhador com os campos informados substituídos.
  Worker copyWith({
    String? id,
    String? masterId,
    String? name,
    String? role,
    String? paymentType,
    double? baseValue,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Worker(
      id: id ?? this.id,
      masterId: masterId ?? this.masterId,
      name: name ?? this.name,
      role: role ?? this.role,
      paymentType: paymentType ?? this.paymentType,
      baseValue: baseValue ?? this.baseValue,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        masterId,
        name,
        role,
        paymentType,
        baseValue,
        isActive,
        createdAt,
      ];
}
