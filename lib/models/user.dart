class User {
  final int? userId;
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? avatarUrl;
  final int? roleId;

  const User({
    this.userId,
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.avatarUrl,
    this.roleId,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int?,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      roleId: map['role_id'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role_id': roleId,
    };
  }
}
