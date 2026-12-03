import 'package:equatable/equatable.dart';

/// Modelo de domínio para o valor de um campo personalizado preenchido por uma entidade.
class CustomFieldValue extends Equatable {
  /// Identificador único do valor.
  final String id;

  /// ID da definição do campo ([CustomFieldDefinition]) ao qual este valor pertence.
  final String fieldId;

  /// ID da entidade (Worker ou Project) dona deste valor.
  final String entityId;

  /// Valor armazenado como string (conversão de tipo é responsabilidade da UI/domínio).
  final String value;

  /// Data e hora de criação do registro.
  final DateTime createdAt;

  const CustomFieldValue({
    required this.id,
    required this.fieldId,
    required this.entityId,
    required this.value,
    required this.createdAt,
  });

  /// Retorna uma cópia do valor com os campos informados substituídos.
  CustomFieldValue copyWith({
    String? id,
    String? fieldId,
    String? entityId,
    String? value,
    DateTime? createdAt,
  }) {
    return CustomFieldValue(
      id: id ?? this.id,
      fieldId: fieldId ?? this.fieldId,
      entityId: entityId ?? this.entityId,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, fieldId, entityId, value, createdAt];
}
