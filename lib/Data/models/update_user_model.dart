class UpdateUserModel {
  final String fullName;
  final String major;
  final String? skills;

  UpdateUserModel({required this.fullName, required this.major, this.skills});

  Map<String, dynamic> toJson() => {
    "FullName": fullName,
    "Major": major,
    "Skills": skills,
  };
}
