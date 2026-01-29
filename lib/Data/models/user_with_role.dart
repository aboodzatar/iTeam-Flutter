class UserWithRole {
  final String userName;
  final String fullName;
  final List<String> roles;

  UserWithRole({
    required this.userName,
    required this.fullName,
    required this.roles,
  });

  factory UserWithRole.fromJson(Map<String, dynamic> json) {
    var roleList = <String>[];
    final rolesJson = json['roles'];

    if (rolesJson != null && rolesJson['\$values'] is List) {
      roleList = List<String>.from(rolesJson['\$values']);
    }

    return UserWithRole(
      userName: json['userName'] ?? 'Unknown',
      fullName: json['fullName'] ?? 'Unknown',
      roles: roleList,
    );
  }
}
