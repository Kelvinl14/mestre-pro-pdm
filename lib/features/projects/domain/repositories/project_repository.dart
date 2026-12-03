import '../models/project.dart';

/// Contrato do repositório de projetos.
abstract class ProjectRepository {
  /// Retorna todos os projetos pertencentes ao MASTER informado.
  Future<List<Project>> getProjects({required String masterId});

  /// Persiste um novo projeto e retorna o registro salvo.
  Future<Project> saveProject(Project project);

  /// Atualiza um projeto existente e retorna o registro atualizado.
  Future<Project> updateProject(Project project);

  /// Remove um projeto pelo seu ID.
  Future<void> deleteProject({required String projectId, required String masterId});
}
