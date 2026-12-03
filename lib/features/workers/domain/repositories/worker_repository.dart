import '../models/worker.dart';

/// Contrato do repositório de trabalhadores.
abstract class WorkerRepository {
  /// Retorna todos os trabalhadores vinculados ao MASTER informado.
  Future<List<Worker>> getWorkers({required String masterId});

  /// Persiste um novo trabalhador e retorna o registro salvo.
  Future<Worker> saveWorker(Worker worker);

  /// Atualiza um trabalhador existente e retorna o registro atualizado.
  Future<Worker> updateWorker(Worker worker);

  /// Remove um trabalhador pelo seu ID.
  Future<void> deleteWorker({required String workerId, required String masterId});
}
