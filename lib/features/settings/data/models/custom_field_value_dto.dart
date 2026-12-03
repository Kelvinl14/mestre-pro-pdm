import '../../domain/models/custom_field_value.dart';

/// DTO (Data Transfer Object) para o valor de campo personalizado vindo do Supabase.
class CustomFieldValueDto {
  final String id;
  final String fieldId;
  final String entityId;
  final String value;
  final String createdAt;

  const CustomFieldValueDto({
    required this.id,
    required this.fieldId,
    required this.entityId,
    required this.value,
    required this.createdAt,
  });

  /// Cria um [CustomFieldValueDto] a partir do modelo de domínio.
  factory CustomFieldValueDto.fromDomain(CustomFieldValue val) {
    return CustomFieldValueDto(
      id: val.id,
      fieldId: val.fieldId,
      entityId: val.entityId,
      value: val.value,
      createdAt: val.createdAt.toIso8601String(),
    );
  }

  /// Desserializa um mapa JSON retornado pelo Supabase em um [CustomFieldValueDto].
  factory CustomFieldValueDto.fromJson(Map<String, dynamic> json) {
    return CustomFieldValueDto(
      id: json['id'] as String,
      fieldId: json['field_id'] as String,
      entityId: json['entity_id'] as String,
      value: json['value'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'field_id': fieldId,
      'entity_id': entityId,
      'value': value,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [CustomFieldValue].
  CustomFieldValue toDomain() {
    return CustomFieldValue(
      id: id,
      fieldId: fieldId,
      entityId: entityId,
      value: value,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
