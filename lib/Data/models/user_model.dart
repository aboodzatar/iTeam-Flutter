class UserProfile {
  final String fullName;
  final String username;
  final String major;
  final String? skills;

  UserProfile({
    required this.fullName,
    required this.username,
    required this.major,
    this.skills,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] ?? 'No Full Name',
      username: json['username'] ?? 'No Username',
      major: json['major'] ?? 'Not Set',
      skills: json['skills'] ?? 'No Skills',
    );
  }
}
