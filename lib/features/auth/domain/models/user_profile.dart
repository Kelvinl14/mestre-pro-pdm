import 'package:equatable/equatable.dart';

/// Perfil de usuário autenticado no Supabase.
class UserProfile extends Equatable {
  /// Identificador único do usuário (UUID do Supabase Auth).
  final String id;

  /// Nome de exibição do usuário.
  final String name;

  /// Papel do usuário: 'ADMIN', 'MASTER' ou 'WORKER'.
  final String role;

  /// Data e hora de criação do perfil.
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.createdAt,
  });

  /// Retorna uma cópia do perfil com os campos informados substituídos.
  UserProfile copyWith({
    String? id,
    String? name,
    String? role,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, role, createdAt];
}
