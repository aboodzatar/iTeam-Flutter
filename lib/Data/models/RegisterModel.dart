// models/register_model.dart

class RegisterModel {
  final String fullName;
  final String username;
  final String password;

  RegisterModel({
    required this.fullName,
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {'fullName': fullName, 'username': username, 'password': password};
  }
}
