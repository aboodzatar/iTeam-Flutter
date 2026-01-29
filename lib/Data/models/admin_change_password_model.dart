class AdminChangePasswordModel {
  final String username;
  final String newPassword;

  AdminChangePasswordModel({required this.username, required this.newPassword});

  Map<String, dynamic> toJson() {
    return {"Username": username, "NewPassword": newPassword};
  }
}
