enum UserRole {
  admin('ADMIN'),
  master('MASTER'),
  worker('WORKER');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.value.toUpperCase() == value.toUpperCase(),
      orElse: () => UserRole.worker,
    );
  }

  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.master:
        return 'Mestre de Obra';
      case UserRole.worker:
        return 'Funcionário';
    }
  }
}
