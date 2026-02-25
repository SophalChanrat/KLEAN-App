class User {
  final int? userId;
  final String name;
  final String email;
  final String password;
  final int? roleId;

  const User({
    this.userId,
    required this.name,
    required this.email,
    required this.password,
    this.roleId,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int?,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      roleId: map['role_id'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'password': password,
      'role_id': roleId,
    };
  }
}
