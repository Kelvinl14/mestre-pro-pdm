import '../models/custom_field_definition.dart';
import '../models/custom_field_value.dart';

/// Contrato do repositório de configurações (campos personalizados).
abstract class SettingsRepository {
  /// Retorna as definições de campos personalizados do MASTER.
  /// Filtra por [entity] ('WORKER' ou 'PROJECT') quando informado.
  Future<List<CustomFieldDefinition>> getFieldDefinitions({
    required String masterId,
    String? entity,
  });

  /// Persiste uma nova definição de campo e retorna o registro salvo.
  Future<CustomFieldDefinition> saveFieldDefinition(CustomFieldDefinition definition);

  /// Remove uma definição de campo pelo seu ID.
  Future<void> deleteFieldDefinition({required String id, required String masterId});

  /// Retorna os valores preenchidos para os campos informados.
  Future<List<CustomFieldValue>> getFieldValues({required List<String> fieldIds});

  /// Insere ou atualiza uma lista de valores de campos personalizados.
  Future<void> upsertFieldValues(List<CustomFieldValue> values);
}
