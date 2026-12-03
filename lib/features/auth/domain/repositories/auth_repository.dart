import '../models/user_profile.dart';

/// Contrato do repositório de autenticação.
abstract class AuthRepository {
  /// Retorna o perfil do usuário atualmente autenticado, ou null se não houver sessão.
  Future<UserProfile?> getCurrentProfile();

  /// Autentica o usuário com e-mail e senha.
  Future<void> signIn({required String email, required String password});

  /// Registra um novo usuário com papel MASTER.
  Future<void> signUpMaster({
    required String name,
    required String email,
    required String password,
  });

  /// Registra um trabalhador usando um código de acesso.
  /// Retorna um mapa com `masterId` e `accessCodeId`.
  Future<Map<String, String>> signUpWorkerWithCode({
    required String name,
    required String email,
    required String password,
    required String code,
  });

  /// Finaliza o cadastro do trabalhador após validação do código.
  Future<void> finalizeWorkerEnrollment({
    required String masterId,
    required String accessCodeId,
    required String name,
  });

  /// Encerra a sessão do usuário autenticado.
  Future<void> signOut();

  /// Verifica se é o primeiro acesso do trabalhador (ainda não completou onboarding).
  Future<bool> getWorkerFirstAccess();

  /// Marca o onboarding do trabalhador como concluído e define seu nome.
  Future<void> completeWorkerFirstAccess({required String name});

  /// Stream que emite o perfil atualizado a cada mudança de estado de autenticação.
  Stream<UserProfile?> get authStateChanges;
}
