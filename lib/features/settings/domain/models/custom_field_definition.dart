import 'package:equatable/equatable.dart';

/// Modelo de domínio para a definição de um campo personalizado.
class CustomFieldDefinition extends Equatable {
  /// Identificador único da definição.
  final String id;

  /// ID do MASTER proprietário do campo.
  final String masterId;

  /// Entidade à qual o campo pertence: 'WORKER' ou 'PROJECT'.
  final String entity;

  /// Rótulo exibido ao usuário.
  final String label;

  /// Tipo do campo: 'text', 'number', 'date' ou 'select'.
  final String type;

  /// Indica se o preenchimento do campo é obrigatório.
  final bool required;

  /// Lista de opções disponíveis (apenas quando [type] == 'select').
  final List<String>? options;

  /// Ordem de exibição do campo em relação aos demais.
  final int order;

  /// Data e hora de criação do registro.
  final DateTime createdAt;

  const CustomFieldDefinition({
    required this.id,
    required this.masterId,
    required this.entity,
    required this.label,
    required this.type,
    required this.required,
    this.options,
    required this.order,
    required this.createdAt,
  });

  /// Retorna uma cópia da definição com os campos informados substituídos.
  CustomFieldDefinition copyWith({
    String? id,
    String? masterId,
    String? entity,
    String? label,
    String? type,
    bool? required,
    List<String>? options,
    int? order,
    DateTime? createdAt,
  }) {
    return CustomFieldDefinition(
      id: id ?? this.id,
      masterId: masterId ?? this.masterId,
      entity: entity ?? this.entity,
      label: label ?? this.label,
      type: type ?? this.type,
      required: required ?? this.required,
      options: options ?? this.options,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        masterId,
        entity,
        label,
        type,
        required,
        options,
        order,
        createdAt,
      ];
}
