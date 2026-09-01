class UserSession {
  const UserSession({
    required this.token,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
  });

  final String token;
  final int userId;
  final String name;
  final String email;
  final String role;

  bool get isClient => role.toLowerCase() == 'client';
  bool get isCourier => role.toLowerCase() == 'courier';

  factory UserSession.fromJson(
    Map<String, dynamic> json, {
    required String token,
  }) {
    return UserSession(
      token: token,
      userId: _readInt(json['id'] ?? json['user_id']),
      name: (json['name'] ?? json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString().toLowerCase(),
    );
  }
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
