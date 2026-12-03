import '../../domain/models/custom_field_definition.dart';

/// DTO (Data Transfer Object) para a definição de campo personalizado vindo do Supabase.
class CustomFieldDefinitionDto {
  final String id;
  final String masterId;
  final String entity;
  final String label;
  final String type;
  final bool required;
  final List<String>? options;
  final int order;
  final String createdAt;

  const CustomFieldDefinitionDto({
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

  /// Cria um [CustomFieldDefinitionDto] a partir do modelo de domínio.
  factory CustomFieldDefinitionDto.fromDomain(CustomFieldDefinition def) {
    return CustomFieldDefinitionDto(
      id: def.id,
      masterId: def.masterId,
      entity: def.entity,
      label: def.label,
      type: def.type,
      required: def.required,
      options: def.options,
      order: def.order,
      createdAt: def.createdAt.toIso8601String(),
    );
  }

  /// Desserializa um mapa JSON retornado pelo Supabase em um [CustomFieldDefinitionDto].
  factory CustomFieldDefinitionDto.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    List<String>? parsedOptions;
    if (rawOptions is List) {
      parsedOptions = rawOptions.map((e) => e.toString()).toList();
    }

    return CustomFieldDefinitionDto(
      id: json['id'] as String,
      masterId: json['master_id'] as String,
      entity: json['entity'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
      required: json['required'] as bool,
      options: parsedOptions,
      order: json['order'] as int,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'master_id': masterId,
      'entity': entity,
      'label': label,
      'type': type,
      'required': required,
      'options': options,
      'order': order,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [CustomFieldDefinition].
  CustomFieldDefinition toDomain() {
    return CustomFieldDefinition(
      id: id,
      masterId: masterId,
      entity: entity,
      label: label,
      type: type,
      required: required,
      options: options,
      order: order,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
