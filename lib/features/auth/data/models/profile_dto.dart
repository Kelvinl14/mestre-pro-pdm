import '../../domain/models/user_profile.dart';

/// DTO (Data Transfer Object) para o perfil de usuário vindo do Supabase.
class ProfileDto {
  final String id;
  final String name;
  final String role;
  final String createdAt;

  const ProfileDto({
    required this.id,
    required this.name,
    required this.role,
    required this.createdAt,
  });

  /// Desserializa um mapa JSON retornado pelo Supabase em um [ProfileDto].
  factory ProfileDto.fromJson(Map<String, dynamic> json) {
    return ProfileDto(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  /// Serializa o DTO para um mapa JSON compatível com o Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'created_at': createdAt,
    };
  }

  /// Converte este DTO para o modelo de domínio [UserProfile].
  UserProfile toDomain() {
    return UserProfile(
      id: id,
      name: name,
      role: role,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
