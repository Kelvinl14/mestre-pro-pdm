/// Hierarquia de falhas do domínio MestrePro.
/// Usada em conjunto com `Either<Failure, T>` nos repositórios.
abstract class Failure {
  final String message;
  const Failure(this.message);
}

/// Sem conexão com a internet ou timeout de rede.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão com a internet']);
}

/// Erro de autenticação (login, token expirado, permissão negada).
class AuthFailure extends Failure {
  const AuthFailure(this.authMessage) : super(authMessage);
  final String authMessage;
}

/// Erro ao acessar ou persistir dados no banco.
class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'Erro ao acessar o banco de dados']);
}

/// Conflito de dados (ex: registro duplicado, violação de constraint).
class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// Dados inválidos ou regra de negócio violada.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
