class Role {
  final int? roleId;
  final String roleName;

  const Role({
    this.roleId,
    required this.roleName,
  });

  factory Role.fromMap(Map<String, dynamic> map) {
    return Role(
      roleId: map['role_id'] as int?,
      roleName: (map['role_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role_id': roleId,
      'role_name': roleName,
    };
  }
}
