class PromoteUserModel {
  final String username;

  PromoteUserModel({required this.username});

  Map<String, dynamic> toJson() {
    return {"Username": username};
  }
}
